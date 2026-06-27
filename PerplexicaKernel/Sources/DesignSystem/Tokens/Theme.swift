import SwiftUI

/// The aggregate design system: all token groups in one value, injected through
/// the environment so any view can read `@Environment(\.theme)`. Bundling tokens
/// behind one seam means a whole alternate theme (high-contrast, a partner brand)
/// is a single value swap — the scalability point of a token system.
public struct Theme: Sendable {
    public var colors: ColorTokens
    public var typography: Typography
    public var spacing: Spacing
    public var radius: Radius
    public var elevation: Elevation
    public var motion: Motion

    public init(
        colors: ColorTokens, typography: Typography, spacing: Spacing,
        radius: Radius, elevation: Elevation, motion: Motion
    ) {
        self.colors = colors
        self.typography = typography
        self.spacing = spacing
        self.radius = radius
        self.elevation = elevation
        self.motion = motion
    }

    public static let perplexica = Theme(
        colors: .perplexica,
        typography: .perplexica,
        spacing: .perplexica,
        radius: .perplexica,
        elevation: .perplexica,
        motion: .perplexica
    )
}

extension EnvironmentValues {
    /// The active design system. Defaults to `.perplexica`; override at the root
    /// with `.environment(\.theme, …)` to re-skin a whole subtree.
    @Entry public var theme: Theme = .perplexica
}
