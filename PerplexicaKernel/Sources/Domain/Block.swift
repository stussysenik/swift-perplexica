import Foundation

/// One renderable unit of an assistant answer.
///
/// The server streams an answer as an ordered sequence of blocks and then patches
/// them in place (RFC-6902) as more tokens arrive — so a block is the unit of both
/// layout and incremental update. Keeping `kind` and `text` separate lets the UI
/// pick a presentation (heading vs. prose vs. code) without re-parsing markdown on
/// every token.
public struct Block: Identifiable, Hashable, Sendable, Codable {
    public typealias ID = Identifier<Block>

    public enum Kind: String, Hashable, Sendable, Codable {
        case heading
        case paragraph
        case code
        case listItem
    }

    public let id: ID
    public let kind: Kind
    public var text: String
    /// Citations referenced by this block, as 1-based `Source.ordinal` values.
    public var citations: [Int]
    /// `true` while tokens are still streaming into this block.
    public var isStreaming: Bool

    public init(
        id: ID,
        kind: Kind = .paragraph,
        text: String,
        citations: [Int] = [],
        isStreaming: Bool = false
    ) {
        self.id = id
        self.kind = kind
        self.text = text
        self.citations = citations
        self.isStreaming = isStreaming
    }
}
