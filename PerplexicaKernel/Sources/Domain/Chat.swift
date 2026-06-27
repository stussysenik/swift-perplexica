import Foundation

/// A conversation: an ordered transcript of messages plus library metadata.
///
/// `updatedAt` is the conflict key for last-write-wins sync (see design.md §Sync):
/// the server's value always wins, the client never invents one.
public struct Chat: Identifiable, Hashable, Sendable, Codable {
    public typealias ID = Identifier<Chat>

    public let id: ID
    public var title: String
    public let createdAt: Date
    public var updatedAt: Date
    public var mode: ModeConfig
    public var messages: [Message]
    public var isBookmarked: Bool
    public var isArchived: Bool

    public init(
        id: ID,
        title: String,
        createdAt: Date,
        updatedAt: Date,
        mode: ModeConfig = .default,
        messages: [Message] = [],
        isBookmarked: Bool = false,
        isArchived: Bool = false
    ) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.mode = mode
        self.messages = messages
        self.isBookmarked = isBookmarked
        self.isArchived = isArchived
    }

    /// The most recent user query, used as a fallback title and library subtitle.
    public var lastQuery: String? {
        messages.last { $0.role == .user }?.text
    }
}
