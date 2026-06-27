import SwiftUI

/// The canonical raised container: surface fill, large radius, soft elevation.
/// Centralizing it means every card in the app shares one corner radius and one
/// shadow recipe — consistency that's invisible when right and obvious when not.
public struct SurfaceCard<Content: View>: View {
    @Environment(\.theme) private var theme

    private let padding: CGFloat?
    private let content: Content

    public init(padding: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    public var body: some View {
        content
            .padding(padding ?? theme.spacing.lg)
            .background(theme.colors.surface, in: .rect(cornerRadius: theme.radius.lg, style: .continuous))
            .elevation(theme.elevation.low)
    }
}
