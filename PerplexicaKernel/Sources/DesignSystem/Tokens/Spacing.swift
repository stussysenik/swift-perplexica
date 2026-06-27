import CoreGraphics

/// Spacing scale on a 4-pt grid. Consistent rhythm is what makes a UI read as
/// "designed"; every gap/padding in the system pulls from these named steps
/// rather than magic numbers.
public struct Spacing: Sendable {
    public var xxs: CGFloat  // 2
    public var xs: CGFloat   // 4
    public var sm: CGFloat   // 8
    public var md: CGFloat   // 12
    public var lg: CGFloat   // 16
    public var xl: CGFloat   // 24
    public var xxl: CGFloat  // 32
    public var xxxl: CGFloat // 48

    public init(
        xxs: CGFloat, xs: CGFloat, sm: CGFloat, md: CGFloat,
        lg: CGFloat, xl: CGFloat, xxl: CGFloat, xxxl: CGFloat
    ) {
        self.xxs = xxs; self.xs = xs; self.sm = sm; self.md = md
        self.lg = lg; self.xl = xl; self.xxl = xxl; self.xxxl = xxxl
    }

    public static let perplexica = Spacing(
        xxs: 2, xs: 4, sm: 8, md: 12, lg: 16, xl: 24, xxl: 32, xxxl: 48
    )
}
