import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var model: AppModel
    @AppStorage("serverHost") private var serverHost = "192.168.0.105"
    @AppStorage("serverPort") private var serverPort = 3000
    @AppStorage("sessionToken") private var sessionToken = "pulse-local"
    @AppStorage("automaticReconnect") private var automaticReconnect = true
    @AppStorage("animationQuality") private var animationQuality = AnimationQuality.balanced.rawValue
    @AppStorage("accentChoice") private var accentChoice = AccentChoice.ion.rawValue
    @AppStorage("oledMode") private var oledMode = true
    @State private var testResult: String?
    @State private var testing = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Server") {
                    TextField("IP address", text: $serverHost).textContentType(.URL).keyboardType(.numbersAndPunctuation).autocorrectionDisabled()
                    TextField("Port", value: $serverPort, format: .number).keyboardType(.numberPad)
                    SecureField("Local session token", text: $sessionToken)
                    Toggle("Automatic reconnection", isOn: $automaticReconnect)
                    Button { testConnection() } label: { HStack { Label("Test connection", systemImage: "network"); Spacer(); if testing { ProgressView() } } }.disabled(testing)
                    if let testResult { Text(testResult).font(.caption).foregroundStyle(testResult.hasPrefix("Connected") ? .green : .orange) }
                }
                Section("Appearance") {
                    Picker("Animation quality", selection: $animationQuality) { ForEach(AnimationQuality.allCases) { Text($0.title).tag($0.rawValue) } }
                    Picker("Accent", selection: $accentChoice) { ForEach(AccentChoice.allCases) { Label($0.title, systemImage: "circle.fill").foregroundStyle($0.color).tag($0.rawValue) } }
                    Toggle("OLED dark mode", isOn: $oledMode)
                }
                Section("Diagnostics") {
                    LabeledContent("Status", value: model.socket.status.label)
                    LabeledContent("Endpoint", value: "\(serverHost):\(serverPort)")
                    LabeledContent("Last synchronization", value: model.socket.lastSync?.formatted(date: .omitted, time: .standard) ?? "Never")
                    LabeledContent("State revision", value: "\(model.simulation.revision)")
                }
                Section {
                    Button("Reconnect") { Task { await model.connect() } }
                    Button("Reset settings", role: .destructive) { reset() }
                }
                Section("About") { LabeledContent("Application", value: "Pulse"); LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0") }
            }
            .scrollContentBackground(.hidden).navigationTitle("Settings")
        }
    }

    private func testConnection() {
        testing = true; testResult = nil
        Task {
            let result = await model.socket.test(host: serverHost, port: serverPort, token: sessionToken)
            testResult = switch result { case .success(let message): "Connected · \(message)"; case .failure(let error): "Failed · \(error.localizedDescription)" }
            testing = false
        }
    }
    private func reset() {
        serverHost = "192.168.0.105"; serverPort = 3000; sessionToken = "pulse-local"; automaticReconnect = true
        animationQuality = AnimationQuality.balanced.rawValue; accentChoice = AccentChoice.ion.rawValue; oledMode = true
    }
}

