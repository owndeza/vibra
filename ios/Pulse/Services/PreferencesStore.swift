import Foundation
import Combine

@MainActor
final class PreferencesStore: ObservableObject {
    @Published var customPatterns: [CustomPattern] = [] { didSet { save(customPatterns, key: "customPatterns") } }
    @Published var sessions: [SessionRecord] = [] { didSet { save(sessions, key: "sessions") } }

    init() {
        customPatterns = load([CustomPattern].self, key: "customPatterns") ?? []
        sessions = load([SessionRecord].self, key: "sessions") ?? []
    }

    func addSession(_ session: SessionRecord) { sessions.insert(session, at: 0) }
    func deleteSessions(at offsets: IndexSet) { sessions.remove(atOffsets: offsets) }
    func upsert(_ pattern: CustomPattern) {
        if let index = customPatterns.firstIndex(where: { $0.id == pattern.id }) { customPatterns[index] = pattern }
        else { customPatterns.append(pattern) }
    }
    func deletePattern(_ pattern: CustomPattern) { customPatterns.removeAll { $0.id == pattern.id } }

    private func save<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) { UserDefaults.standard.set(data, forKey: key) }
    }
    private func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}

