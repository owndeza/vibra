import SwiftUI

struct WaveformView: View {
    let pattern: PatternKind
    var intensity: Double = 65
    var frequency: Double = 1.2
    var active = true
    var samples = 72
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: reduceMotion ? 1 : 1 / 60, paused: !active)) { timeline in
            Canvas { context, size in
                let time = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
                var path = Path()
                for index in 0...samples {
                    let progress = Double(index) / Double(samples)
                    let phase = progress * 1.7 + time * frequency * 0.45
                    let sample = pattern.sample(at: phase)
                    let centered = (sample - 0.5) * 2
                    let x = size.width * progress
                    let y = size.height / 2 - centered * size.height * 0.38 * intensity / 100
                    index == 0 ? path.move(to: CGPoint(x: x, y: y)) : path.addLine(to: CGPoint(x: x, y: y))
                }
                context.addFilter(.shadow(color: Color(hex: 0x48E5FF).opacity(0.7), radius: 7))
                context.stroke(path, with: .linearGradient(Gradient(colors: [Color(hex: 0x8B5CF6), Color(hex: 0x48E5FF)]), startPoint: .zero, endPoint: CGPoint(x: size.width, y: 0)), lineWidth: 2.2)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(pattern.title) live waveform")
    }
}

