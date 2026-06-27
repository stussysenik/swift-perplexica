import SwiftUI

/// Three dots that wave while the assistant is "thinking" (pre-stream).
///
/// Uses `PhaseAnimator`, which drives a self-contained, looping spring without a
/// `repeatForever` `withAnimation` or any timer state. Each dot offsets its phase
/// via the per-phase animation delay, producing the wave. Reduce Motion shows
/// three steady dots.
public struct TypingDots: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let dotSize: CGFloat = 6

    public init() {}

    public var body: some View {
        HStack(spacing: theme.spacing.xs) {
            ForEach(0..<3, id: \.self) { index in
                dot(index: index)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Searching")
    }

    @ViewBuilder
    private func dot(index: Int) -> some View {
        let circle = Circle()
            .fill(theme.colors.textTertiary)
            .frame(width: dotSize, height: dotSize)

        if reduceMotion {
            circle
        } else {
            circle.phaseAnimator([false, true]) { view, lifted in
                view
                    .opacity(lifted ? 1 : 0.3)
                    .offset(y: lifted ? -3 : 0)
            } animation: { _ in
                .easeInOut(duration: 0.45).delay(Double(index) * 0.14)
            }
        }
    }
}
