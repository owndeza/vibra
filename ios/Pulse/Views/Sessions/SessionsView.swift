import SwiftUI

struct SessionsView: View {
    @EnvironmentObject private var model: AppModel
    var body: some View {
        NavigationStack {
            Group {
                if model.store.sessions.isEmpty {
                    ContentUnavailableView("No sessions yet", systemImage: "waveform.path.ecg", description: Text("Completed simulations appear here with their signal settings."))
                } else {
                    List {
                        Section {
                            HStack(spacing: 20) {
                                metric("Sessions", "\(model.store.sessions.count)")
                                metric("Total", totalDuration)
                                metric("Average", "\(Int(averageIntensity))%")
                            }.padding(.vertical, 8).listRowBackground(Color.clear)
                        }
                        Section("History") {
                            ForEach(model.store.sessions) { session in SessionRow(session: session) }
                            .onDelete(perform: model.store.deleteSessions)
                        }
                    }.scrollContentBackground(.hidden)
                }
            }.navigationTitle("Sessions")
        }
    }
    private func metric(_ label: String, _ value: String) -> some View { VStack(alignment: .leading, spacing: 4) { Text(value).font(.title3.bold()).foregroundStyle(Color(hex: 0x48E5FF)); Text(label).font(.caption).foregroundStyle(.secondary) }.frame(maxWidth: .infinity, alignment: .leading) }
    private var totalDuration: String { Duration.seconds(model.store.sessions.reduce(0) { $0 + $1.duration }).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated)) }
    private var averageIntensity: Double { model.store.sessions.reduce(0) { $0 + $1.averageIntensity } / Double(max(model.store.sessions.count, 1)) }
}

private struct SessionRow: View {
    let session: SessionRecord
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: session.pattern.symbol).font(.title3).foregroundStyle(Color(hex: 0x8B5CF6)).frame(width: 42, height: 42).background(Color(hex: 0x8B5CF6).opacity(0.14), in: Circle())
            VStack(alignment: .leading, spacing: 4) { Text(session.pattern.title).font(.headline); Text(session.startedAt.formatted(date: .abbreviated, time: .shortened)).font(.caption).foregroundStyle(.secondary) }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) { Text(Duration.seconds(session.duration).formatted(.time(pattern: .minuteSecond))).font(.subheadline.monospacedDigit()); Text("\(Int(session.averageIntensity))% · \(session.frequency, specifier: "%.1f") Hz").font(.caption).foregroundStyle(.secondary) }
        }.padding(.vertical, 5)
    }
}

