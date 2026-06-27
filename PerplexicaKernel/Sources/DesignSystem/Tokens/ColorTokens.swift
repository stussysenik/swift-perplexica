import SwiftUI

/// **Tier 2 — semantic color tokens.** Every token is named for its *role*, not
/// its hue, and resolves light/dark automatically. Components reference these
/// (`theme.colors.surface`), never `Palette`. This is the single seam a designer
/// re-skins through.
public struct ColorTokens: Sendable {
    public var background: Color       // app canvas
    public var surface: Color          // cards, rows
    public var surfaceElevated: Color  // sheets, popovers, raised cards
    public var separator: Color
    public var fieldBackground: Color  // text fields, search bar

    public var textPrimary: Color
    public var textSecondary: Color
    public var textTertiary: Color

    public var accent: Color
    public var accentSoft: Color       // tinted accent background
    public var onAccent: Color         // foreground on `accent`
    public var sourceAccent: Color     // citation / source affordances

    public var success: Color
    public var warning: Color
    public var danger: Color

    public init(
        background: Color, surface: Color, surfaceElevated: Color, separator: Color,
        fieldBackground: Color, textPrimary: Color, textSecondary: Color, textTertiary: Color,
        accent: Color, accentSoft: Color, onAccent: Color, sourceAccent: Color,
        success: Color, warning: Color, danger: Color
    ) {
        self.background = background
        self.surface = surface
        self.surfaceElevated = surfaceElevated
        self.separator = separator
        self.fieldBackground = fieldBackground
        self.textPrimary = textPrimary
        self.textSecondary = textSecondary
        self.textTertiary = textTertiary
        self.accent = accent
        self.accentSoft = accentSoft
        self.onAccent = onAccent
        self.sourceAccent = sourceAccent
        self.success = success
        self.warning = warning
        self.danger = danger
    }

    /// The default Perplexica mapping. Light and dark are tuned independently —
    /// dark uses a near-black canvas with slightly raised surfaces for depth.
    public static let perplexica = ColorTokens(
        background: .adaptive(light: Palette.neutral50, dark: Palette.neutral950),
        surface: .adaptive(light: Palette.neutral0, dark: Palette.neutral900),
        surfaceElevated: .adaptive(light: Palette.neutral0, dark: Palette.neutral800),
        separator: .adaptive(light: Palette.neutral200, dark: Palette.neutral800),
        fieldBackground: .adaptive(light: Palette.neutral100, dark: Palette.neutral800),
        textPrimary: .adaptive(light: Palette.neutral900, dark: Palette.neutral50),
        textSecondary: .adaptive(light: Palette.neutral600, dark: Palette.neutral300),
        textTertiary: .adaptive(light: Palette.neutral400, dark: Palette.neutral500),
        accent: .adaptive(light: Palette.iris600, dark: Palette.iris400),
        accentSoft: .adaptive(light: Palette.iris300.opacity(0.30), dark: Palette.iris500.opacity(0.22)),
        onAccent: Palette.neutral0,
        sourceAccent: .adaptive(light: Palette.teal600, dark: Palette.teal400),
        success: .adaptive(light: Palette.green500, dark: Palette.green500),
        warning: .adaptive(light: Palette.amber500, dark: Palette.amber500),
        danger: .adaptive(light: Palette.red500, dark: Palette.red500)
    )
}
