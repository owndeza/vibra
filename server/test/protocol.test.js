import test from "node:test";
import assert from "node:assert/strict";
import { applyEvent, defaultState, parseMessage } from "../src/protocol.js";

test("parses supported events", () => {
  const result = parseMessage('{"type":"simulation.intensity","payload":{"value":72},"id":"a"}');
  assert.equal(result.ok, true);
  assert.equal(result.value.id, "a");
});

test("rejects malformed and unsupported messages", () => {
  assert.equal(parseMessage("{").ok, false);
  assert.equal(parseMessage('{"type":"device.activate"}').ok, false);
});

test("applies and validates state transitions", () => {
  const started = applyEvent(defaultState, { type: "simulation.start", payload: {} }, 123);
  assert.equal(started.isRunning, true);
  assert.equal(started.startedAt, 123);
  const changed = applyEvent(started, { type: "simulation.frequency", payload: { value: 2.4 } });
  assert.equal(changed.frequency, 2.4);
  assert.throws(() => applyEvent(changed, { type: "simulation.intensity", payload: { value: 101 } }));
});

