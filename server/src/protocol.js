export const eventTypes = Object.freeze([
  "simulation.start",
  "simulation.stop",
  "simulation.intensity",
  "simulation.frequency",
  "simulation.pattern",
  "simulation.state"
]);

export const defaultState = Object.freeze({
  isRunning: false,
  intensity: 65,
  frequency: 1.2,
  pattern: "pulse",
  startedAt: null,
  revision: 0
});

const patterns = new Set(["constant", "pulse", "wave", "heartbeat", "rhythm", "random", "custom"]);

export function parseMessage(raw) {
  let envelope;
  try {
    envelope = JSON.parse(raw.toString());
  } catch {
    return { ok: false, error: "Message must be valid JSON" };
  }
  if (!envelope || typeof envelope !== "object" || Array.isArray(envelope)) {
    return { ok: false, error: "Message must be a JSON object" };
  }
  if (!eventTypes.includes(envelope.type)) {
    return { ok: false, error: "Unsupported event type" };
  }
  if (envelope.payload !== undefined && (!envelope.payload || typeof envelope.payload !== "object" || Array.isArray(envelope.payload))) {
    return { ok: false, error: "Payload must be an object" };
  }
  return { ok: true, value: { type: envelope.type, payload: envelope.payload ?? {}, id: String(envelope.id ?? crypto.randomUUID()) } };
}

export function applyEvent(state, event, now = Date.now()) {
  const next = { ...state, revision: state.revision + 1 };
  switch (event.type) {
    case "simulation.start":
      next.isRunning = true;
      next.startedAt = state.isRunning ? state.startedAt : now;
      break;
    case "simulation.stop":
      next.isRunning = false;
      next.startedAt = null;
      break;
    case "simulation.intensity": {
      const value = Number(event.payload.value);
      if (!Number.isFinite(value) || value < 0 || value > 100) throw new Error("Intensity must be between 0 and 100");
      next.intensity = value;
      break;
    }
    case "simulation.frequency": {
      const value = Number(event.payload.value);
      if (!Number.isFinite(value) || value < 0.2 || value > 5) throw new Error("Frequency must be between 0.2 and 5 Hz");
      next.frequency = value;
      break;
    }
    case "simulation.pattern":
      if (!patterns.has(event.payload.value)) throw new Error("Unknown pattern");
      next.pattern = event.payload.value;
      break;
    case "simulation.state": {
      const candidate = event.payload.state;
      if (!candidate || typeof candidate !== "object") throw new Error("State payload is required");
      const intensity = Number(candidate.intensity);
      const frequency = Number(candidate.frequency);
      if (!Number.isFinite(intensity) || intensity < 0 || intensity > 100) throw new Error("Invalid state intensity");
      if (!Number.isFinite(frequency) || frequency < 0.2 || frequency > 5) throw new Error("Invalid state frequency");
      if (!patterns.has(candidate.pattern)) throw new Error("Invalid state pattern");
      Object.assign(next, {
        isRunning: Boolean(candidate.isRunning),
        intensity,
        frequency,
        pattern: candidate.pattern,
        startedAt: candidate.isRunning ? (Number(candidate.startedAt) || now) : null
      });
      break;
    }
  }
  return next;
}

export function envelope(type, payload, id = crypto.randomUUID()) {
  return JSON.stringify({ type, payload, id, sentAt: new Date().toISOString() });
}

