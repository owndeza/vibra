import Foundation
import Combine

enum ConnectionStatus: Equatable {
    case disconnected, connecting, connected, reconnecting, failed(String)
    var label: String {
        switch self { case .disconnected: "Offline"; case .connecting: "Connecting"; case .connected: "Live"; case .reconnecting: "Reconnecting"; case .failed: "Issue" }
    }
}

private struct IncomingEnvelope: Decodable {
    let type: String
    let payload: Payload
    struct Payload: Decodable { let state: SimulationState?; let message: String? }
}

@MainActor
final class WebSocketService: ObservableObject {
    @Published private(set) var status: ConnectionStatus = .disconnected
    @Published private(set) var lastSync: Date?
    var onState: ((SimulationState) -> Void)?

    private var socket: URLSessionWebSocketTask?
    private var receiveTask: Task<Void, Never>?
    private var reconnectTask: Task<Void, Never>?
    private var configuration: (host: String, port: Int, token: String, reconnect: Bool)?
    private var intentionalDisconnect = false

    func connect(host: String, port: Int, token: String, reconnect: Bool) async {
        disconnect(intentional: true)
        configuration = (host, port, token, reconnect)
        intentionalDisconnect = false
        status = .connecting
        var components = URLComponents()
        components.scheme = "ws"; components.host = host; components.port = port; components.path = "/ws"
        components.queryItems = [URLQueryItem(name: "token", value: token)]
        guard let url = components.url else { status = .failed("Invalid server address"); return }
        let task = URLSession.shared.webSocketTask(with: url)
        socket = task
        task.resume()
        status = .connected
        receiveTask = Task { [weak self] in await self?.receiveLoop(task) }
    }

    func disconnect(intentional: Bool = true) {
        intentionalDisconnect = intentional
        receiveTask?.cancel(); reconnectTask?.cancel()
        socket?.cancel(with: .goingAway, reason: nil)
        socket = nil
        if intentional { status = .disconnected }
    }

    func send(type: String, value: Any? = nil) async {
        guard let socket else { return }
        var payload: [String: Any] = [:]
        if let value { payload["value"] = value }
        let object: [String: Any] = ["type": type, "payload": payload, "id": UUID().uuidString]
        do { try await socket.send(.data(try JSONSerialization.data(withJSONObject: object))) }
        catch { await handleDisconnect(error) }
    }

    func test(host: String, port: Int, token: String) async -> Result<String, Error> {
        var request = URLRequest(url: URL(string: "http://\(host):\(port)/api/state")!)
        request.timeoutInterval = 5
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else { throw URLError(.userAuthenticationRequired) }
            return .success("Server responded successfully")
        } catch { return .failure(error) }
    }

    private func receiveLoop(_ task: URLSessionWebSocketTask) async {
        do {
            while !Task.isCancelled {
                let message = try await task.receive()
                let data: Data = switch message { case .data(let data): data; case .string(let string): Data(string.utf8); @unknown default: Data() }
                let incoming = try JSONDecoder().decode(IncomingEnvelope.self, from: data)
                if incoming.type == "simulation.state", let state = incoming.payload.state {
                    lastSync = Date(); onState?(state)
                } else if incoming.type == "error", let message = incoming.payload.message { status = .failed(message) }
            }
        } catch { await handleDisconnect(error) }
    }

    private func handleDisconnect(_ error: Error) async {
        guard !intentionalDisconnect else { return }
        status = .failed(error.localizedDescription)
        guard let configuration, configuration.reconnect else { return }
        status = .reconnecting
        reconnectTask?.cancel()
        reconnectTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            await self?.connect(host: configuration.host, port: configuration.port, token: configuration.token, reconnect: true)
        }
    }
}

