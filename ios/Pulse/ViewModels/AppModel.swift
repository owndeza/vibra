import SwiftUI

@MainActor
final class AppModel: ObservableObject {
    @Published var simulation = SimulationState()
    @Published var selectedTab: AppTab = .pulse
    @Published var sessionStartedAt: Date?
    let socket = WebSocketService()
    let store = PreferencesStore()

    @AppStorage("serverHost") var serverHost = "192.168.0.105"
    @AppStorage("serverPort") var serverPort = 3000
    @AppStorage("sessionToken") var sessionToken = "pulse-local"
    @AppStorage("automaticReconnect") var automaticReconnect = true

    init() {
        socket.onState = { [weak self] state in
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) { self?.simulation = state }
        }
    }

    func connect() async { await socket.connect(host: serverHost, port: serverPort, token: sessionToken, reconnect: automaticReconnect) }

    func toggleSimulation() async {
        if simulation.isRunning {
            let duration = Date().timeIntervalSince(sessionStartedAt ?? Date())
            store.addSession(SessionRecord(startedAt: sessionStartedAt ?? Date(), duration: duration, averageIntensity: simulation.intensity, frequency: simulation.frequency, pattern: simulation.pattern))
            sessionStartedAt = nil
            simulation.isRunning = false
            await socket.send(type: "simulation.stop")
        } else {
            sessionStartedAt = Date(); simulation.isRunning = true
            await socket.send(type: "simulation.start")
        }
        Haptic.impact()
    }

    func setIntensity(_ value: Double) {
        simulation.intensity = value
        Task { await socket.send(type: "simulation.intensity", value: value) }
    }
    func setFrequency(_ value: Double) {
        simulation.frequency = value
        Task { await socket.send(type: "simulation.frequency", value: value) }
    }
    func selectPattern(_ pattern: PatternKind) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { simulation.pattern = pattern }
        Task { await socket.send(type: "simulation.pattern", value: pattern.rawValue) }
    }
}

enum AppTab: String, CaseIterable, Identifiable {
    case pulse, patterns, sessions, settings
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
    var symbol: String { switch self { case .pulse: "waveform.path.ecg"; case .patterns: "circle.hexagongrid.fill"; case .sessions: "clock.arrow.circlepath"; case .settings: "gearshape.fill" } }
}

