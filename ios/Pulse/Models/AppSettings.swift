import SwiftUI

enum AnimationQuality: String, CaseIterable, Identifiable {
    case efficient, balanced, ultra
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
    var samples: Int { switch self { case .efficient: 40; case .balanced: 72; case .ultra: 120 } }
}

enum AccentChoice: String, CaseIterable, Identifiable {
    case ion, electric, plasma
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
    var color: Color {
        switch self { case .ion: Color(hex: 0x8B5CF6); case .electric: Color(hex: 0x2F7BFF); case .plasma: Color(hex: 0x48E5FF) }
    }
}

