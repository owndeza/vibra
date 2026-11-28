# Pulse

Pulse is a native iOS visual signal simulator with real-time local synchronization. It pairs a Swift 6 / SwiftUI iOS 17 app with an Express and `ws` backend.

## Repository

- `ios/` — SwiftUI MVVM application, resources, unit tests, and XcodeGen specification
- `server/` — authenticated multi-client WebSocket server and tests
- `docs/` — architecture and wire protocol
- `.github/workflows/ci.yml` — Node tests plus iOS simulator build and tests

## Start the server

Install Node.js 22 or later, then:

```sh
cd server
npm ci
npm test
npm start
```

The service listens on `0.0.0.0:3000`. Its health endpoint is `http://192.168.0.105:3000/health`. The default local session token is `pulse-local`; override it with `PULSE_TOKEN`.

Allow inbound TCP port 3000 through the host firewall and ensure the iPhone is on the same Wi-Fi network.

## Build the iOS app

Requirements: macOS, Xcode 16 or later, and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```sh
cd ios
xcodegen generate
open Pulse.xcodeproj
```

Select an Apple development team for the Pulse target, choose an iOS 17+ simulator or device, and Run. On first connection, accept the Local Network permission prompt. The default endpoint is `192.168.0.105:3000` and can be changed in Settings.

For a command-line simulator build:

```sh
xcodebuild test -project Pulse.xcodeproj -scheme Pulse \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro,OS=latest' \
  CODE_SIGNING_ALLOWED=NO
```

## Accessibility and performance

Pulse uses scalable native type, meaningful accessibility labels, high-contrast state indicators, and honors Reduce Motion. Canvas rendering targets 60 FPS and follows the display refresh rate where supported; the Ultra quality setting increases waveform sampling for 120 Hz devices.

See [architecture](docs/ARCHITECTURE.md) and [protocol](docs/PROTOCOL.md) for implementation details.

