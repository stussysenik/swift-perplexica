import SwiftUI

/// A single drop shadow. Soft, low-opacity, vertically biased — the recipe that
/// reads as real elevation rather than a hard outline (Jakub's "shadow over
/// border on varied backgrounds").
public struct Shadow: Sendable {
    public var color: Color
    public var radius: CGFloat
    public var x: CGFloat
    public var y: CGFloat

    public init(color: Color, radius: CGFloat, x: CGFloat = 0, y: CGFloat) {
        self.color = color; self.radius = radius; self.x = x; self.y = y
    }

    public static let none = Shadow(color: .clear, radius: 0, y: 0)
}

/// Semantic elevation steps. Higher elevation = larger, softer shadow.
public struct Elevation: Sendable {
    public var low: Shadow      // resting cards
    public var medium: Shadow   // hovered / pressed cards
    public var high: Shadow     // sheets, popovers

    public init(low: Shadow, medium: Shadow, high: Shadow) {
        self.low = low; self.medium = medium; self.high = high
    }

    public static let perplexica = Elevation(
        low: Shadow(color: .black.opacity(0.06), radius: 6, y: 3),
        medium: Shadow(color: .black.opacity(0.10), radius: 14, y: 7),
        high: Shadow(color: .black.opacity(0.16), radius: 28, y: 14)
    )
}

extension View {
    /// Applies a `Shadow` token. Prefer this over raw `.shadow(...)` so elevation
    /// stays consistent across the system.
    public func elevation(_ shadow: Shadow) -> some View {
        self.shadow(color: shadow.color, radius: shadow.radius, x: shadow.x, y: shadow.y)
    }
}
