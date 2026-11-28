import test from "node:test";
import assert from "node:assert/strict";
import { WebSocket } from "ws";
import { createPulseServer } from "../src/app.js";

function nextMessage(ws) {
  return new Promise((resolve, reject) => {
    const timeout = setTimeout(() => reject(new Error("Timed out")), 2000);
    ws.once("message", data => { clearTimeout(timeout); resolve(JSON.parse(data)); });
  });
}

test("authenticates clients and synchronizes state", async () => {
  const pulse = createPulseServer({ token: "test", logger: { info() {}, error() {} } });
  await new Promise(resolve => pulse.server.listen(0, "127.0.0.1", resolve));
  const { port } = pulse.server.address();
  const first = new WebSocket(`ws://127.0.0.1:${port}/ws?token=test`);
  const second = new WebSocket(`ws://127.0.0.1:${port}/ws?token=test`);
  const firstInitial = nextMessage(first);
  const secondInitial = nextMessage(second);
  await Promise.all([new Promise(r => first.once("open", r)), new Promise(r => second.once("open", r))]);
  await Promise.all([firstInitial, secondInitial]);
  const received = nextMessage(second);
  first.send(JSON.stringify({ type: "simulation.intensity", payload: { value: 88 }, id: "evt" }));
  const update = await received;
  assert.equal(update.payload.state.intensity, 88);
  assert.equal(update.payload.acknowledgedEvent, "evt");
  first.close(); second.close();
  await Promise.all([new Promise(r => first.once("close", r)), new Promise(r => second.once("close", r))]);
  await pulse.close();
});

