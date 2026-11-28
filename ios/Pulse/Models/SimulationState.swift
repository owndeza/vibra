import Foundation

struct SimulationState: Codable, Equatable, Sendable {
    var isRunning = false
    var intensity = 65.0
    var frequency = 1.2
    var pattern: PatternKind = .pulse
    var startedAt: Double?
    var revision = 0
}

enum PatternKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case constant, pulse, wave, heartbeat, rhythm, random, custom
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
    var symbol: String {
        switch self {
        case .constant: "minus"
        case .pulse: "dot.radiowaves.left.and.right"
        case .wave: "water.waves"
        case .heartbeat: "heart.fill"
        case .rhythm: "metronome.fill"
        case .random: "shuffle"
        case .custom: "slider.horizontal.3"
        }
    }

    func sample(at phase: Double) -> Double {
        let x = phase.truncatingRemainder(dividingBy: 1)
        switch self {
        case .constant: return 0.55
        case .pulse: return pow(max(0, sin(x * .pi)), 4)
        case .wave: return (sin(x * .pi * 2) + 1) / 2
        case .heartbeat:
            return gaussian(x, 0.18, 0.025) * 0.7 + gaussian(x, 0.28, 0.018) + gaussian(x, 0.42, 0.04) * 0.35
        case .rhythm: return x < 0.12 || (x > 0.42 && x < 0.52) ? 0.9 : 0.18
        case .random: return (sin(x * 43.1) * sin(x * 17.7) + 1) / 2
        case .custom: return (sin(x * .pi * 2) + sin(x * .pi * 6) * 0.35 + 1) / 2
        }
    }

    private func gaussian(_ x: Double, _ center: Double, _ width: Double) -> Double {
        exp(-pow(x - center, 2) / (2 * pow(width, 2)))
    }
}

struct CustomPattern: Codable, Identifiable, Equatable, Sendable {
    var id = UUID()
    var name: String
    var points: [Double]
    var updatedAt = Date()
}

struct SessionRecord: Codable, Identifiable, Equatable, Sendable {
    var id = UUID()
    var startedAt: Date
    var duration: TimeInterval
    var averageIntensity: Double
    var frequency: Double
    var pattern: PatternKind
}

