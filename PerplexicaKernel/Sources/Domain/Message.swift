import Foundation

/// A single turn in a chat — either the user's query or the assistant's answer.
///
/// Modeled as one type with a `role` rather than a `UserMessage`/`AssistantMessage`
/// split because the transcript is a homogeneous, ordered list; the `answer`
/// payload is simply empty for user turns.
public struct Message: Identifiable, Hashable, Sendable, Codable {
    public typealias ID = Identifier<Message>

    public enum Role: String, Hashable, Sendable, Codable {
        case user
        case assistant
    }

    /// Lifecycle of an assistant answer as it streams.
    public enum Status: String, Hashable, Sendable, Codable {
        case pending      // queued, no tokens yet
        case streaming    // blocks arriving
        case complete
        case failed
    }

    public let id: ID
    public let role: Role
    public let createdAt: Date
    /// The user's query text (user turns) — also shown above a streaming answer.
    public var text: String
    /// Ordered answer blocks (assistant turns).
    public var blocks: [Block]
    /// Citations for the whole answer, indexed by `Source.ordinal`.
    public var sources: [Source]
    public var status: Status

    public init(
        id: ID,
        role: Role,
        createdAt: Date,
        text: String,
        blocks: [Block] = [],
        sources: [Source] = [],
        status: Status = .complete
    ) {
        self.id = id
        self.role = role
        self.createdAt = createdAt
        self.text = text
        self.blocks = blocks
        self.sources = sources
        self.status = status
    }

    public var isStreaming: Bool { status == .streaming || status == .pending }
}
