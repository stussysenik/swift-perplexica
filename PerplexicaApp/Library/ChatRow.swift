import DesignSystem
import Domain
import SwiftUI

/// One row in the library list: title, last query, focus mode, and recency.
struct ChatRow: View {
    @Environment(\.theme) private var theme

    let chat: Chat

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            VStack(alignment: .leading, spacing: theme.spacing.xxs) {
                Text(chat.title)
                    .font(theme.typography.headline)
                    .foregroundStyle(theme.colors.textPrimary)
                    .lineLimit(1)
                if let query = chat.lastQuery {
                    Text(query)
                        .font(theme.typography.subheadline)
                        .foregroundStyle(theme.colors.textSecondary)
                        .lineLimit(1)
                }
                HStack(spacing: theme.spacing.sm) {
                    Label(chat.mode.focus.title, systemImage: chat.mode.focus.systemImage)
                    Text("· \(chat.updatedAt, format: .relative(presentation: .named))")
                }
                .font(theme.typography.caption)
                .foregroundStyle(theme.colors.textTertiary)
            }
            Spacer(minLength: 0)
            if chat.isBookmarked {
                Image(systemName: "bookmark.fill")
                    .foregroundStyle(theme.colors.accent)
                    .accessibilityLabel("Saved")
            }
        }
        .padding(.vertical, theme.spacing.xs)
        .contentShape(.rect)
    }
}
