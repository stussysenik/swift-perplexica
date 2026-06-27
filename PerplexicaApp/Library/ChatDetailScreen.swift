import DesignSystem
import Domain
import SwiftUI

/// Read view of a stored chat — the offline-cache experience. Reuses `AnswerView`
/// so a cached answer renders identically to a live one (minus the streaming).
struct ChatDetailScreen: View {
    @Environment(\.theme) private var theme

    let chat: Chat

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.spacing.xl) {
                ForEach(chat.messages) { message in
                    switch message.role {
                    case .user:
                        Text(message.text)
                            .font(theme.typography.title2.weight(.semibold))
                            .foregroundStyle(theme.colors.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    case .assistant:
                        AnswerView(blocks: message.blocks, sources: message.sources)
                    }
                }
            }
            .frame(maxWidth: 760, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(theme.spacing.lg)
        }
        .background(theme.colors.background)
        .navigationTitle(chat.title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}
