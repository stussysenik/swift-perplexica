import Domain
import Foundation

/// State for the library (chat history) screen.
public struct LibraryState: Equatable, Sendable {
    public enum Filter: String, CaseIterable, Sendable, Identifiable {
        case all, bookmarked, archived
        public var id: String { rawValue }
        public var title: String {
            switch self {
            case .all: "All"
            case .bookmarked: "Saved"
            case .archived: "Archived"
            }
        }
    }

    public var chats: [Chat]
    public var filter: Filter
    public var isLoading: Bool
    public var errorMessage: String?

    public init(
        chats: [Chat] = [],
        filter: Filter = .all,
        isLoading: Bool = false,
        errorMessage: String? = nil
    ) {
        self.chats = chats
        self.filter = filter
        self.isLoading = isLoading
        self.errorMessage = errorMessage
    }

    /// Derived view: filtered + most-recent-first. Kept as a computed property so
    /// it's always consistent with `chats`/`filter` and never stored stale.
    public var visibleChats: [Chat] {
        chats
            .filter { chat in
                switch filter {
                case .all: !chat.isArchived
                case .bookmarked: chat.isBookmarked && !chat.isArchived
                case .archived: chat.isArchived
                }
            }
            .sorted { $0.updatedAt > $1.updatedAt }
    }
}
