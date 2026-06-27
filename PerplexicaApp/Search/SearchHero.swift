import DesignSystem
import SwiftUI

/// The idle/empty state: an animated aurora behind the wordmark and a few example
/// prompts. Tapping a prompt runs it. Doubles as the showcase for the animated
/// `MeshGradient` background.
struct SearchHero: View {
    @Environment(\.theme) private var theme

    var onSelectPrompt: (String) -> Void

    private let examples = [
        "How does on-device AI work on Apple platforms?",
        "Spring vs. timing curves in UI motion",
        "Best espresso ratio for a light roast",
    ]

    var body: some View {
        ZStack {
            AuroraBackground()
            VStack(spacing: theme.spacing.lg) {
                Spacer()
                VStack(spacing: theme.spacing.sm) {
                    Image(systemName: "sparkle.magnifyingglass")
                        .font(.system(size: 44, weight: .semibold))
                        .foregroundStyle(theme.colors.accent)
                    Text("Perplexica")
                        .font(theme.typography.display)
                        .foregroundStyle(theme.colors.textPrimary)
                    Text("Source-traceable answers, natively.")
                        .font(theme.typography.callout)
                        .foregroundStyle(theme.colors.textSecondary)
                }

                VStack(spacing: theme.spacing.sm) {
                    ForEach(examples, id: \.self) { prompt in
                        Button { onSelectPrompt(prompt) } label: {
                            HStack {
                                Text(prompt)
                                    .font(theme.typography.subheadline)
                                    .foregroundStyle(theme.colors.textSecondary)
                                    .multilineTextAlignment(.leading)
                                Spacer(minLength: theme.spacing.sm)
                                Image(systemName: "arrow.up.right")
                                    .font(.caption)
                                    .foregroundStyle(theme.colors.textTertiary)
                            }
                            .padding(theme.spacing.md)
                            .background(theme.colors.surface.opacity(0.7), in: .rect(cornerRadius: theme.radius.md, style: .continuous))
                        }
                        .buttonStyle(.pressable)
                    }
                }
                .frame(maxWidth: 460)
                Spacer()
            }
            .padding(theme.spacing.xl)
        }
    }
}
