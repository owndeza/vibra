# Pulse WebSocket protocol

The endpoint is `ws://<host>:<port>/ws?token=<local-token>`. The default token is `pulse-local`; set `PULSE_TOKEN` on the server and the same token in app Settings for a private local session.

Every client message has this envelope:

```json
{"type":"simulation.intensity","payload":{"value":72},"id":"client-event-id"}
```

Supported client events:

| Event | Payload | Validation |
| --- | --- | --- |
| `simulation.start` | `{}` | Starts the visual session |
| `simulation.stop` | `{}` | Stops the visual session |
| `simulation.intensity` | `{"value": number}` | 0 through 100 |
| `simulation.frequency` | `{"value": number}` | 0.2 through 5 Hz |
| `simulation.pattern` | `{"value": string}` | One of the seven pattern identifiers |
| `simulation.state` | `{"state": object}` | Complete validated visual state |

The server broadcasts canonical state:

```json
{
  "type": "simulation.state",
  "payload": {
    "state": {
      "isRunning": true,
      "intensity": 72,
      "frequency": 1.2,
      "pattern": "pulse",
      "startedAt": 1795815900000,
      "revision": 8
    },
    "source": "a1b2c3d4",
    "acknowledgedEvent": "client-event-id"
  },
  "sentAt": "2026-11-28T10:25:00.000Z"
}
```

Invalid messages receive an `error` envelope and do not change state. Messages are limited to 16 KiB. All protocol state is visual simulation state only.

