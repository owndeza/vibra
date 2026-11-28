import express from "express";
import http from "node:http";
import crypto from "node:crypto";
import { WebSocketServer, WebSocket } from "ws";
import { applyEvent, defaultState, envelope, parseMessage } from "./protocol.js";

export function createPulseServer({ token = process.env.PULSE_TOKEN ?? "pulse-local", logger = console } = {}) {
  const app = express();
  app.disable("x-powered-by");
  app.use(express.json({ limit: "16kb" }));
  let state = { ...defaultState };
  const server = http.createServer(app);
  const wss = new WebSocketServer({ noServer: true, maxPayload: 16 * 1024 });

  app.get("/health", (_req, res) => res.json({ status: "ok", clients: wss.clients.size, state }));
  app.get("/api/state", authenticateHTTP(token), (_req, res) => res.json(state));

  server.on("upgrade", (request, socket, head) => {
    const url = new URL(request.url, "http://localhost");
    const supplied = url.searchParams.get("token") ?? bearer(request.headers.authorization);
    if (url.pathname !== "/ws" || !safeEqual(supplied, token)) {
      socket.write("HTTP/1.1 401 Unauthorized\r\nConnection: close\r\n\r\n");
      socket.destroy();
      return;
    }
    wss.handleUpgrade(request, socket, head, ws => wss.emit("connection", ws, request));
  });

  wss.on("connection", (ws, request) => {
    const client = crypto.randomUUID().slice(0, 8);
    ws.isAlive = true;
    logger.info(`[pulse] client ${client} connected from ${request.socket.remoteAddress}`);
    ws.send(envelope("simulation.state", { state, source: "server" }));
    ws.on("pong", () => { ws.isAlive = true; });
    ws.on("message", raw => {
      const parsed = parseMessage(raw);
      if (!parsed.ok) return sendError(ws, parsed.error);
      try {
        state = applyEvent(state, parsed.value);
        broadcast(envelope("simulation.state", { state, source: client, acknowledgedEvent: parsed.value.id }));
      } catch (error) {
        sendError(ws, error.message, parsed.value.id);
      }
    });
    ws.on("error", error => logger.error(`[pulse] client ${client} error: ${error.message}`));
    ws.on("close", (code) => logger.info(`[pulse] client ${client} disconnected (${code})`));
  });

  const heartbeat = setInterval(() => {
    for (const ws of wss.clients) {
      if (!ws.isAlive) { ws.terminate(); continue; }
      ws.isAlive = false;
      ws.ping();
    }
  }, 15_000);
  heartbeat.unref();

  function broadcast(data) {
    for (const client of wss.clients) if (client.readyState === WebSocket.OPEN) client.send(data);
  }
  function sendError(ws, message, eventId) {
    if (ws.readyState === WebSocket.OPEN) ws.send(JSON.stringify({ type: "error", payload: { message, eventId }, sentAt: new Date().toISOString() }));
  }
  async function close() {
    clearInterval(heartbeat);
    for (const client of wss.clients) client.close(1001, "Server shutting down");
    await new Promise(resolve => wss.close(resolve));
    if (server.listening) await new Promise((resolve, reject) => server.close(error => error ? reject(error) : resolve()));
  }
  return { app, server, wss, close, getState: () => ({ ...state }) };
}

function bearer(header = "") { return header.startsWith("Bearer ") ? header.slice(7) : ""; }
function safeEqual(left = "", right = "") {
  const a = Buffer.from(left); const b = Buffer.from(right);
  return a.length === b.length && crypto.timingSafeEqual(a, b);
}
function authenticateHTTP(token) {
  return (req, res, next) => safeEqual(bearer(req.headers.authorization), token) ? next() : res.status(401).json({ error: "Unauthorized" });
}

