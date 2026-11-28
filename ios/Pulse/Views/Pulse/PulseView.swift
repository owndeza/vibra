import SwiftUI

struct PulseView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @State private var buttonTrigger = 0
    @AppStorage("animationQuality") private var animationQuality = AnimationQuality.balanced.rawValue
    @AppStorage("accentChoice") private var accentChoice = AccentChoice.ion.rawValue

    private var accent: Color { AccentChoice(rawValue: accentChoice)?.color ?? Color(hex: 0x8B5CF6) }
    private var samples: Int { AnimationQuality(rawValue: animationQuality)?.samples ?? 72 }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Pulse").font(.largeTitle.weight(.bold))
                        Text(model.simulation.pattern.title).font(.subheadline).foregroundStyle(.white.opacity(0.48))
                    }
                    Spacer(); ConnectionPill(service: model.socket)
                }
                PulseOrb(state: model.simulation).frame(maxHeight: verticalSizeClass == .compact ? 230 : 350)
                WaveformView(pattern: model.simulation.pattern, intensity: model.simulation.intensity, frequency: model.simulation.frequency, active: model.simulation.isRunning, samples: samples)
                    .frame(height: 82).padding(.horizontal, 12).glassPanel(cornerRadius: 18)
                controls
                startButton
            }
            .padding(.horizontal, 20).padding(.top, 16)
        }
    }

    private var controls: some View {
        VStack(spacing: 20) {
            SignalSlider(title: "Intensity", valueText: "\(Int(model.simulation.intensity))%", value: Binding(get: { model.simulation.intensity }, set: model.setIntensity), range: 0...100, step: 1, accent: accent)
            Divider().overlay(.white.opacity(0.08))
            SignalSlider(title: "Frequency", valueText: String(format: "%.1f Hz", model.simulation.frequency), value: Binding(get: { model.simulation.frequency }, set: model.setFrequency), range: 0.2...5, accent: Color(hex: 0x48E5FF))
        }.padding(20).glassPanel()
    }

    private var startButton: some View {
        Button {
            buttonTrigger += 1
            Task { await model.toggleSimulation() }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: model.simulation.isRunning ? "stop.fill" : "play.fill")
                Text(model.simulation.isRunning ? "Stop simulation" : "Start simulation").fontWeight(.semibold)
                Spacer()
                if model.simulation.isRunning { SessionTimer(startedAt: model.sessionStartedAt) }
            }
            .padding(.horizontal, 22).frame(height: 58)
            .background(LinearGradient(colors: model.simulation.isRunning ? [Color(hex: 0x582B8A), Color(hex: 0x32185D)] : [Color(hex: 0x7849FF), Color(hex: 0x236FEF)], startPoint: .leading, endPoint: .trailing), in: Capsule())
            .shadow(color: Color(hex: 0x5F43FF).opacity(0.48), radius: 18, y: 8)
        }
        .buttonStyle(.plain)
        .keyframeAnimator(initialValue: ButtonAnimationValues(), trigger: buttonTrigger) { content, value in
            content.scaleEffect(value.scale).rotationEffect(.degrees(value.rotation))
        } keyframes: { _ in
            KeyframeTrack(\.scale) { SpringKeyframe(0.94, duration: 0.12); SpringKeyframe(1, duration: 0.25) }
            KeyframeTrack(\.rotation) { LinearKeyframe(-1, duration: 0.08); SpringKeyframe(0, duration: 0.2) }
        }
    }
}

private struct ButtonAnimationValues { var scale = 1.0; var rotation = 0.0 }

private struct SessionTimer: View {
    let startedAt: Date?
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let elapsed = max(0, timeline.date.timeIntervalSince(startedAt ?? timeline.date))
            Text(Duration.seconds(elapsed).formatted(.time(pattern: .minuteSecond))).font(.system(.body, design: .monospaced, weight: .medium))
        }
    }
}

