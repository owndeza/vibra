import SwiftUI

struct RootView: View {
    @EnvironmentObject private var model: AppModel
    @Namespace private var tabNamespace
    @AppStorage("oledMode") private var oledMode = true
    @AppStorage("accentChoice") private var accentChoice = AccentChoice.ion.rawValue

    var body: some View {
        ZStack(alignment: .bottom) {
            (oledMode ? Color.black : Color(hex: 0x080912)).ignoresSafeArea()
            AnimatedMeshBackground().ignoresSafeArea().opacity(0.55)
            Group {
                switch model.selectedTab {
                case .pulse: PulseView()
                case .patterns: PatternsView()
                case .sessions: SessionsView()
                case .settings: SettingsView()
                }
            }
            .transition(.opacity.combined(with: .scale(scale: 0.985)))
            .safeAreaPadding(.bottom, 84)
            BottomNavigation(selection: $model.selectedTab, namespace: tabNamespace)
                .padding(.horizontal, 18)
                .padding(.bottom, 8)
        }
        .tint(AccentChoice(rawValue: accentChoice)?.color ?? Color(hex: 0x8B5CF6))
    }
}

private struct BottomNavigation: View {
    @Binding var selection: AppTab
    let namespace: Namespace.ID
    var body: some View {
        HStack(spacing: 4) {
            ForEach(AppTab.allCases) { tab in
                Button {
                    Haptic.impact()
                    withAnimation(.spring(response: 0.42, dampingFraction: 0.78)) { selection = tab }
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: tab.symbol).font(.system(size: 18, weight: .semibold))
                        Text(tab.title).font(.caption2.weight(.medium))
                    }
                    .foregroundStyle(selection == tab ? .white : .white.opacity(0.48))
                    .frame(maxWidth: .infinity).frame(height: 58)
                    .background {
                        if selection == tab {
                            Capsule().fill(Color(hex: 0x7147FF).opacity(0.28))
                                .matchedGeometryEffect(id: "selectedTab", in: namespace)
                                .overlay(Capsule().stroke(Color(hex: 0x8B5CF6).opacity(0.36)))
                        }
                    }
                }.buttonStyle(.plain).accessibilityLabel(tab.title)
            }
        }
        .padding(6)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().stroke(.white.opacity(0.12)))
        .shadow(color: Color(hex: 0x5B31FF).opacity(0.18), radius: 24, y: 8)
    }
}

struct AnimatedMeshBackground: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        TimelineView(.animation(minimumInterval: reduceMotion ? 1 : 1 / 30)) { timeline in
            Canvas { context, size in
                let t = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate * 0.08
                context.addFilter(.blur(radius: 70))
                let blobs: [(Color, CGPoint, CGFloat)] = [
                    (Color(hex: 0x5224B5), CGPoint(x: size.width * (0.18 + 0.08 * sin(t)), y: size.height * 0.20), size.width * 0.48),
                    (Color(hex: 0x075EBB), CGPoint(x: size.width * 0.88, y: size.height * (0.45 + 0.09 * cos(t * 1.3))), size.width * 0.42),
                    (Color(hex: 0x26085E), CGPoint(x: size.width * (0.45 + 0.12 * cos(t)), y: size.height * 0.78), size.width * 0.50)
                ]
                for (color, point, radius) in blobs {
                    context.fill(Path(ellipseIn: CGRect(x: point.x - radius / 2, y: point.y - radius / 2, width: radius, height: radius)), with: .color(color.opacity(0.38)))
                }
            }
        }.allowsHitTesting(false)
    }
}

