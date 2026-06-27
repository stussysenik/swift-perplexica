import SwiftUI

/// Scroll-driven enter animation for list rows: as a row crosses into the
/// viewport it fades, lifts, de-blurs and settles to full scale.
///
/// Implemented with `scrollTransition`, so SwiftUI evaluates the effect against
/// live scroll position on the render server — smooth and interruptible by design,
/// unlike an `onAppear` one-shot that fights fast flings. Honors Reduce Motion.
public struct ScrollRevealModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public func body(content: Content) -> some View {
        if reduceMotion {
            content
        } else {
            content.scrollTransition(.interactive(timingCurve: .easeInOut)) { view, phase in
                view
                    .opacity(phase.isIdentity ? 1 : 0)
                    .scaleEffect(phase.isIdentity ? 1 : 0.97)
                    .blur(radius: phase.isIdentity ? 0 : 6)
                    .offset(y: phase.isIdentity ? 0 : 16)
            }
        }
    }
}

extension View {
    /// Reveal this row as it scrolls into view. Pair with rows inside a
    /// `ScrollView`/`List`; no-op under Reduce Motion.
    public func scrollReveal() -> some View {
        modifier(ScrollRevealModifier())
    }
}
