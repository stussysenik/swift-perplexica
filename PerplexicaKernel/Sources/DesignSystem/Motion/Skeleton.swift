import SwiftUI

/// A shimmering placeholder block for loading states. Compose several to sketch a
/// screen's layout before data lands — far calmer than a spinner.
///
/// The shimmer is driven by `TimelineView(.animation)`, so the highlight advances
/// on the display link every frame independent of view state, and the moving
/// gradient is composited on the GPU. Reduce Motion shows a static fill.
public struct Skeleton: View {
    @Environment(\.theme) private var theme

    private let cornerRadius: CGFloat?

    public init(cornerRadius: CGFloat? = nil) {
        self.cornerRadius = cornerRadius
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius ?? theme.radius.sm, style: .continuous)
        shape
            .fill(theme.colors.fieldBackground)
            .overlay { ShimmerHighlight().clipShape(shape) }
            .accessibilityHidden(true)
    }
}

/// The travelling highlight used by `Skeleton` (and reusable as an overlay).
public struct ShimmerHighlight: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let period: TimeInterval = 1.3

    public init() {}

    public var body: some View {
        if reduceMotion {
            Color.clear
        } else {
            TimelineView(.animation) { timeline in
                GeometryReader { geo in
                    // Normalised 0...1 sweep position derived purely from the clock.
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    let progress = (t.truncatingRemainder(dividingBy: period)) / period
                    let bandWidth = geo.size.width * 0.55
                    let x = CGFloat(progress) * (geo.size.width + bandWidth) - bandWidth

                    LinearGradient(
                        colors: [.clear, .white.opacity(0.55), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: bandWidth)
                    .offset(x: x)
                    .blendMode(.plusLighter)
                }
            }
        }
    }
}
