import SwiftUI

/// Semantic type scale. Each token maps to a built-in text style so it scales
/// with Dynamic Type for free, while `design`/`weight` give the brand its voice
/// (rounded display headings over a neutral reading body). Components ask for a
/// role (`theme.typography.headline`) and never hardcode `.system(size:)`, which
/// keeps accessibility sizing working everywhere.
public struct Typography: Sendable {
    public var display: Font     // hero / brand wordmark
    public var largeTitle: Font
    public var title: Font
    public var title2: Font
    public var headline: Font
    public var body: Font
    public var callout: Font
    public var subheadline: Font
    public var footnote: Font
    public var caption: Font
    public var mono: Font        // code blocks, source URLs

    public init(
        display: Font, largeTitle: Font, title: Font, title2: Font, headline: Font,
        body: Font, callout: Font, subheadline: Font, footnote: Font, caption: Font, mono: Font
    ) {
        self.display = display
        self.largeTitle = largeTitle
        self.title = title
        self.title2 = title2
        self.headline = headline
        self.body = body
        self.callout = callout
        self.subheadline = subheadline
        self.footnote = footnote
        self.caption = caption
        self.mono = mono
    }

    public static let perplexica = Typography(
        display: .system(.largeTitle, design: .rounded).weight(.bold),
        largeTitle: .system(.largeTitle, design: .rounded).weight(.semibold),
        title: .system(.title, design: .rounded).weight(.semibold),
        title2: .system(.title2, design: .rounded).weight(.semibold),
        headline: .system(.headline).weight(.semibold),
        body: .system(.body),
        callout: .system(.callout),
        subheadline: .system(.subheadline),
        footnote: .system(.footnote),
        caption: .system(.caption),
        mono: .system(.callout, design: .monospaced)
    )
}
