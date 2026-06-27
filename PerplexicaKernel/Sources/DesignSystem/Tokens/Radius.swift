import CoreGraphics

/// Corner-radius scale. `pill` is intentionally huge so capsule shapes stay
/// capsule at any height without per-call math.
public struct Radius: Sendable {
    public var sm: CGFloat    // 8  — chips, small controls
    public var md: CGFloat    // 12 — buttons, fields
    public var lg: CGFloat    // 16 — cards
    public var xl: CGFloat    // 22 — sheets, hero cards
    public var pill: CGFloat  // 999

    public init(sm: CGFloat, md: CGFloat, lg: CGFloat, xl: CGFloat, pill: CGFloat) {
        self.sm = sm; self.md = md; self.lg = lg; self.xl = xl; self.pill = pill
    }

    public static let perplexica = Radius(sm: 8, md: 12, lg: 16, xl: 22, pill: 999)
}
