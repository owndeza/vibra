import { createPulseServer } from "./app.js";

const port = Number(process.env.PORT ?? 3000);
const host = process.env.HOST ?? "0.0.0.0";
const pulse = createPulseServer();

pulse.server.listen(port, host, () => console.log(`[pulse] listening on http://${host}:${port}`));

let shuttingDown = false;
async function shutdown(signal) {
  if (shuttingDown) return;
  shuttingDown = true;
  console.log(`[pulse] ${signal} received, closing connections`);
  await pulse.close();
  process.exit(0);
}
process.on("SIGINT", () => shutdown("SIGINT"));
process.on("SIGTERM", () => shutdown("SIGTERM"));
process.on("uncaughtException", error => { console.error(error); shutdown("uncaughtException"); });

