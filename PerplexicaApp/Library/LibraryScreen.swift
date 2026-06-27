import DesignSystem
import Domain
import Feature
import SwiftUI

/// Chat history with a filter (All / Saved / Archived). A projection of
/// `LibraryState`: rows come from `visibleChats`, bookmarking is an optimistic
/// action. Loads via `.task` so it refreshes whenever the screen appears.
struct LibraryScreen: View {
    @Environment(\.theme) private var theme

    let store: Store<LibraryState, LibraryAction>

    var body: some View {
        List {
            ForEach(store.state.visibleChats) { chat in
                NavigationLink(value: chat) {
                    ChatRow(chat: chat)
                }
                .listRowBackground(theme.colors.background)
                .swipeActions(edge: .trailing) {
                    bookmarkButton(for: chat)
                }
                .contextMenu {
                    bookmarkButton(for: chat)
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(theme.colors.background)
        .safeAreaInset(edge: .top) { filterBar }
        .overlay { emptyState }
        .navigationTitle("Library")
        .navigationDestination(for: Chat.self) { ChatDetailScreen(chat: $0) }
        .task { store.send(.task) }
    }

    private var filterBar: some View {
        Picker("Filter", selection: store.binding(\.filter, send: LibraryAction.filterChanged)) {
            ForEach(LibraryState.Filter.allCases) { filter in
                Text(filter.title).tag(filter)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, theme.spacing.lg)
        .padding(.vertical, theme.spacing.sm)
        .background(.bar)
    }

    @ViewBuilder
    private var emptyState: some View {
        if store.state.visibleChats.isEmpty && !store.state.isLoading {
            ContentUnavailableView(
                "No chats",
                systemImage: "tray",
                description: Text("Searches you run will appear here.")
            )
        }
    }

    private func bookmarkButton(for chat: Chat) -> some View {
        Button(
            chat.isBookmarked ? "Remove from Saved" : "Save",
            systemImage: chat.isBookmarked ? "bookmark.slash" : "bookmark"
        ) {
            store.send(.toggleBookmark(chat.id))
        }
        .tint(theme.colors.accent)
    }
}
