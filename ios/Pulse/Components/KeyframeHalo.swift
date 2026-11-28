import SwiftUI

struct KeyframeHalo: View {
    let trigger: Int

    var body: some View {
        Capsule()
            .stroke(Color.white.opacity(0.55), lineWidth: 1)
            .allowsHitTesting(false)
            .keyframeAnimator(initialValue: CGFloat.zero, trigger: trigger) { halo, progress in
                halo
                    .scaleEffect(1 + (progress * 0.16))
                    .opacity(1 - progress)
            } keyframes: { _ in
                KeyframeTrack {
                    LinearKeyframe(1, duration: 0.42)
                }
            }
    }
}
