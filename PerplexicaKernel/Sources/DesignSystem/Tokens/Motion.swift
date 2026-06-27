import SwiftUI

/// Semantic motion tokens.
///
/// Motion is a design token like color or spacing — not an ad-hoc `.animation`
/// at each call site. Everything is spring-based: springs are physical and
/// **interruptible**, so a tap mid-animation retargets smoothly instead of
/// snapping (the SwiftUI equivalent of GSAP's overwrite/interrupt behaviour).
/// Durations follow the audit principles loaded for this project — fast and
/// near-zero bounce for high-frequency UI (Emil's restraint), a touch of bounce
/// reserved for genuine emphasis (Jakub's polish).
public struct Motion: Sendable {
    /// High-frequency feedback: button press, toggle. Fast, no bounce.
    public var microFeedback: Animation
    /// Content enter/exit and layout changes. The default for most transitions.
    public var transition: Animation
    /// Reserved for true emphasis moments (a result landing, a celebratory mark).
    public var emphasis: Animation
    /// Large surfaces: sheets, sidebars, navigation. Calm and weighty.
    public var gentle: Animation

    // Raw springs for `KeyframeAnimator` / `PhaseAnimator` / `Spring.value(...)`,
    // where an `Animation` isn't enough and we need the curve itself.
    public var microSpring: Spring
    public var transitionSpring: Spring
    public var emphasisSpring: Spring

    public init(
        microFeedback: Animation, transition: Animation, emphasis: Animation, gentle: Animation,
        microSpring: Spring, transitionSpring: Spring, emphasisSpring: Spring
    ) {
        self.microFeedback = microFeedback
        self.transition = transition
        self.emphasis = emphasis
        self.gentle = gentle
        self.microSpring = microSpring
        self.transitionSpring = transitionSpring
        self.emphasisSpring = emphasisSpring
    }

    public static let perplexica = Motion(
        microFeedback: .spring(duration: 0.22, bounce: 0),
        transition: .spring(duration: 0.42, bounce: 0),
        emphasis: .spring(duration: 0.5, bounce: 0.22),
        gentle: .spring(duration: 0.55, bounce: 0),
        microSpring: Spring(duration: 0.22, bounce: 0),
        transitionSpring: Spring(duration: 0.42, bounce: 0),
        emphasisSpring: Spring(duration: 0.5, bounce: 0.22)
    )
}

extension Animation {
    /// Reduce-Motion gate. When the user prefers reduced motion we collapse to a
    /// quick cross-fade instead of removing feedback entirely — animation is
    /// accessibility-sensitive, not optional. Pass `accessibilityReduceMotion`.
    public func respectingReduceMotion(_ reduce: Bool) -> Animation {
        reduce ? .easeOut(duration: 0.12) : self
    }
}
