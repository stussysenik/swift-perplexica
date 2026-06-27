import SwiftUI

/// A slow, brand-tinted animated mesh gradient for hero/empty states.
///
/// Built on `MeshGradient` (a GPU primitive). The four corners are pinned so the
/// canvas always fills; only the edge-midpoints and centre drift on independent
/// sine/cosine phases, which reads as a living aurora without the points ever
/// crossing or tearing. `TimelineView(.animation)` supplies the clock, so the
/// whole effect is render-server work — no `@State`, no main-thread animation.
/// Reduce Motion renders the gradient at a fixed instant.
public struct AuroraBackground: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init() {}

    public var body: some View {
        Group {
            if reduceMotion {
                mesh(at: 0)
            } else {
                TimelineView(.animation) { timeline in
                    mesh(at: timeline.date.timeIntervalSinceReferenceDate)
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private func mesh(at time: TimeInterval) -> some View {
        let t = Float(time)

        // Drift helper: small amplitude so interior points never reach the edges.
        func drift(_ base: SIMD2<Float>, _ ax: Float, _ ay: Float, _ phase: Float) -> SIMD2<Float> {
            SIMD2(base.x + ax * sin(t * 0.25 + phase), base.y + ay * cos(t * 0.2 + phase))
        }

        let points: [SIMD2<Float>] = [
            SIMD2(0, 0),                                   SIMD2(0.5, 0),                          SIMD2(1, 0),
            drift(SIMD2(0, 0.5), 0, 0.05, 1.0),            drift(SIMD2(0.5, 0.5), 0.06, 0.06, 2.0), drift(SIMD2(1, 0.5), 0, 0.05, 3.0),
            SIMD2(0, 1),                                   drift(SIMD2(0.5, 1), 0.05, 0, 4.0),     SIMD2(1, 1),
        ]

        let c = theme.colors
        let colors: [Color] = [
            c.background,        c.accentSoft,        c.background,
            c.accentSoft,        c.accent.opacity(0.30), c.sourceAccent.opacity(0.22),
            c.background,        c.accentSoft,        c.background,
        ]

        return MeshGradient(width: 3, height: 3, points: points, colors: colors)
    }
}
