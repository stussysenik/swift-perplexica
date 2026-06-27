import DesignSystem
import Domain
import SwiftUI

/// A single citation as a compact, tappable card. Lives in the app layer (not the
/// design system) because it binds a `Domain.Source` to design-system primitives —
/// the design system stays domain-agnostic and reusable.
struct SourceCard: View {
    @Environment(\.theme) private var theme

    let source: Source

    var body: some View {
        Link(destination: source.url) {
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                HStack(spacing: theme.spacing.xs) {
                    ordinalBadge
                    favicon
                    Text(source.host)
                        .font(theme.typography.caption)
                        .foregroundStyle(theme.colors.textTertiary)
                        .lineLimit(1)
                }
                Text(source.title)
                    .font(theme.typography.subheadline.weight(.medium))
                    .foregroundStyle(theme.colors.textPrimary)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .frame(width: 200, height: 116, alignment: .topLeading)
            .padding(theme.spacing.md)
            .background(theme.colors.surface, in: .rect(cornerRadius: theme.radius.lg, style: .continuous))
            .elevation(theme.elevation.low)
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("Source \(source.ordinal): \(source.title), \(source.host)")
    }

    private var ordinalBadge: some View {
        Text("\(source.ordinal)")
            .font(theme.typography.caption.weight(.bold))
            .foregroundStyle(theme.colors.onAccent)
            .frame(width: 18, height: 18)
            .background(theme.colors.sourceAccent, in: .circle)
    }

    private var favicon: some View {
        AsyncImage(url: source.faviconURL) { image in
            image.resizable().scaledToFit()
        } placeholder: {
            Image(systemName: "globe").resizable().scaledToFit()
                .foregroundStyle(theme.colors.textTertiary)
        }
        .frame(width: 14, height: 14)
        .clipShape(.rect(cornerRadius: 3))
    }
}
