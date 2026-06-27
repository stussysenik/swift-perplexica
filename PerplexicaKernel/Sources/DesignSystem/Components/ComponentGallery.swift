import SwiftUI

/// A living catalogue of the design system — every token group and component on
/// one screen. It's both documentation (the fastest way to review the system) and
/// a regression surface (visual drift shows up here first). The app surfaces it
/// behind a "Design System" entry.
public struct ComponentGallery: View {
    @Environment(\.theme) private var theme

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.spacing.xl) {
                section("Color") { colorRow }
                section("Buttons") { buttonRow }
                section("Chips") { chipRow }
                section("Card") {
                    SurfaceCard {
                        VStack(alignment: .leading, spacing: theme.spacing.sm) {
                            Text("Surface card").font(theme.typography.headline)
                            Text("Shared radius + elevation recipe.")
                                .font(theme.typography.subheadline)
                                .foregroundStyle(theme.colors.textSecondary)
                        }
                    }
                }
                section("Loading") {
                    VStack(alignment: .leading, spacing: theme.spacing.sm) {
                        Skeleton().frame(height: 16)
                        Skeleton().frame(width: 220, height: 16)
                        HStack(spacing: theme.spacing.sm) {
                            TypingDots()
                            Text("Thinking…").font(theme.typography.subheadline)
                                .foregroundStyle(theme.colors.textSecondary)
                        }
                    }
                }
                section("Streaming text") {
                    StreamingText(
                        "SwiftUI offloads opacity and transform animations to the render server for GPU-bound, sixty-frame motion.",
                        isStreaming: false
                    )
                }
            }
            .padding(theme.spacing.lg)
        }
        .background(theme.colors.background)
        .navigationTitle("Design System")
    }

    @ViewBuilder
    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            Text(title.uppercased())
                .font(theme.typography.caption.weight(.semibold))
                .foregroundStyle(theme.colors.textTertiary)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var colorRow: some View {
        HStack(spacing: theme.spacing.sm) {
            swatch(theme.colors.accent, "accent")
            swatch(theme.colors.sourceAccent, "source")
            swatch(theme.colors.surface, "surface")
            swatch(theme.colors.success, "success")
            swatch(theme.colors.danger, "danger")
        }
    }

    private func swatch(_ color: Color, _ name: String) -> some View {
        VStack(spacing: theme.spacing.xs) {
            RoundedRectangle(cornerRadius: theme.radius.md, style: .continuous)
                .fill(color)
                .frame(width: 52, height: 52)
                .overlay(RoundedRectangle(cornerRadius: theme.radius.md).strokeBorder(theme.colors.separator, lineWidth: 1))
            Text(name).font(theme.typography.caption).foregroundStyle(theme.colors.textTertiary)
        }
    }

    private var buttonRow: some View {
        VStack(spacing: theme.spacing.sm) {
            DSButton("Primary", systemImage: "sparkle.magnifyingglass", fillWidth: true) {}
            HStack(spacing: theme.spacing.sm) {
                DSButton("Secondary", variant: .secondary) {}
                DSButton("Ghost", variant: .ghost) {}
            }
        }
    }

    private var chipRow: some View {
        FlowLayout(spacing: theme.spacing.sm, lineSpacing: theme.spacing.sm) {
            Chip("All", systemImage: "globe", isSelected: true) {}
            Chip("Academic", systemImage: "graduationcap") {}
            Chip("Writing", systemImage: "pencil.and.outline") {}
            Chip("YouTube", systemImage: "play.rectangle") {}
        }
    }
}

#Preview("Component Gallery") {
    NavigationStack { ComponentGallery() }
}
