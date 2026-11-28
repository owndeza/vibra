import SwiftUI

struct SignalSlider: View {
    let title: String
    let valueText: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    var step: Double = 0.1
    let accent: Color

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text(title).font(.subheadline.weight(.medium)).foregroundStyle(.white.opacity(0.65))
                Spacer()
                Text(valueText).font(.system(.body, design: .rounded, weight: .semibold)).contentTransition(.numericText())
            }
            Slider(value: $value, in: range, step: step)
                .tint(accent)
                .shadow(color: accent.opacity(0.55), radius: 7)
                .accessibilityValue(valueText)
        }
    }
}

struct ConnectionPill: View {
    @ObservedObject var service: WebSocketService
    var body: some View {
        HStack(spacing: 7) {
            Circle().fill(service.status == .connected ? Color.green : Color.orange).frame(width: 7, height: 7)
                .shadow(color: service.status == .connected ? .green : .orange, radius: 5)
            Text(service.status.label).font(.caption.weight(.semibold))
            if service.lastSync != nil { Image(systemName: "arrow.triangle.2.circlepath").font(.caption2).foregroundStyle(Color(hex: 0x48E5FF)) }
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(.white.opacity(0.07), in: Capsule()).overlay(Capsule().stroke(.white.opacity(0.1)))
        .accessibilityLabel("Server status: \(service.status.label)")
    }
}

