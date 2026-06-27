import SwiftUI

/// The system button. Three intent variants share one geometry and the shared
/// press animation, so calls stay declarative (`DSButton("Search", …)`) and the
/// look is impossible to drift. A text label is always present, so VoiceOver gets
/// a real name even for icon-led buttons.
public struct DSButton: View {
    public enum Variant: Sendable {
        case primary    // filled accent — the one main action
        case secondary  // outlined — alternative actions
        case ghost      // text-only — low-emphasis / inline
    }

    @Environment(\.theme) private var theme

    private let title: String
    private let systemImage: String?
    private let variant: Variant
    private let fillWidth: Bool
    private let action: () -> Void

    public init(
        _ title: String,
        systemImage: String? = nil,
        variant: Variant = .primary,
        fillWidth: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.variant = variant
        self.fillWidth = fillWidth
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: theme.spacing.sm) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
            }
            .font(theme.typography.headline)
            .padding(.vertical, theme.spacing.md)
            .padding(.horizontal, theme.spacing.xl)
            .frame(maxWidth: fillWidth ? .infinity : nil)
            .foregroundStyle(foreground)
            .background(background, in: .capsule)
            .overlay {
                if variant == .secondary {
                    Capsule().strokeBorder(theme.colors.separator, lineWidth: 1)
                }
            }
            .contentShape(.capsule)
        }
        .buttonStyle(.pressable)
    }

    private var foreground: Color {
        switch variant {
        case .primary: theme.colors.onAccent
        case .secondary, .ghost: theme.colors.accent
        }
    }

    private var background: AnyShapeStyle {
        switch variant {
        case .primary: AnyShapeStyle(theme.colors.accent)
        case .secondary: AnyShapeStyle(theme.colors.surface)
        case .ghost: AnyShapeStyle(.clear)
        }
    }
}
