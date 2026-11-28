import SwiftUI

struct PulseOrb: View {
    let state: SimulationState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: reduceMotion ? 1 : 1 / 60, paused: !state.isRunning)) { timeline in
            let t = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
            let beat = state.pattern.sample(at: t * state.frequency)
            ZStack {
                ForEach(0..<4, id: \.self) { index in
                    let phase = (t * state.frequency * 0.35 + Double(index) / 4).truncatingRemainder(dividingBy: 1)
                    Circle().stroke(Color(hex: index.isMultiple(of: 2) ? 0x8B5CF6 : 0x48E5FF).opacity(state.isRunning ? (1 - phase) * 0.34 : 0.08), lineWidth: 1.2)
                        .scaleEffect(0.62 + phase * 0.64)
                }
                Circle().fill(RadialGradient(colors: [Color(hex: 0x48E5FF).opacity(0.55), Color(hex: 0x6F3CFF).opacity(0.38), .clear], center: .center, startRadius: 0, endRadius: 112))
                    .scaleEffect(0.88 + beat * state.intensity / 100 * 0.14)
                    .blur(radius: 2)
                Circle().stroke(AngularGradient(colors: [Color(hex: 0x48E5FF), Color(hex: 0x8B5CF6), Color(hex: 0x2F7BFF), Color(hex: 0x48E5FF)], center: .center), lineWidth: 3)
                    .padding(46).rotationEffect(.degrees(t * 18))
                    .shadow(color: Color(hex: 0x6F3CFF).opacity(0.9), radius: 14)
                VStack(spacing: 3) {
                    Text("\(Int(state.intensity))").font(.system(size: 54, weight: .ultraLight, design: .rounded)).contentTransition(.numericText())
                    Text("INTENSITY").font(.caption2.weight(.bold)).tracking(2).foregroundStyle(.white.opacity(0.45))
                }
            }
        }
        .phaseAnimator([0.98, 1.02], trigger: state.isRunning) { content, scale in
            content.scaleEffect(reduceMotion ? 1 : scale)
        } animation: { _ in .easeInOut(duration: 1.8).repeatForever(autoreverses: true) }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .combine)
    }
}

