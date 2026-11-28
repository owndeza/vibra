# Pulse architecture

Pulse is a native SwiftUI iOS 17 application using MVVM and Swift Concurrency. `AppModel` owns the visual simulation state and coordinates `WebSocketService` and `PreferencesStore`. Views render that state with `TimelineView` and `Canvas`; they never own network state.

## Runtime flow

1. The app connects to `ws://192.168.0.105:3000/ws?token=pulse-local`.
2. The server authenticates the local session and immediately sends canonical state.
3. A control interaction updates the local model for immediate feedback and sends a narrow event.
4. The server validates the event, updates its canonical state, increments the revision, and broadcasts `simulation.state` to every client.
5. Each client applies the state on the main actor using a spring transition.

The server is authoritative. Reconnecting clients converge on its latest state. Heartbeat pings remove dead sockets every 15 seconds. Client reconnect attempts begin after two seconds and can be disabled in Settings.

## Rendering

The pulse orb and waveform are resolution-independent Canvas drawings. Time is supplied by `TimelineView`; animation pauses when appropriate. Quality changes waveform sample density. Reduce Motion freezes ambient mesh movement and nonessential continuous transitions while preserving control feedback and state changes.

## Persistence

Connection and appearance preferences use `AppStorage`. Custom patterns and completed session summaries are encoded to `UserDefaults` by `PreferencesStore`. No device control, health data, or personal data is transmitted.

