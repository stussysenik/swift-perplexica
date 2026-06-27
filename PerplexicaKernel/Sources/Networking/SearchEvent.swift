import Domain
import Foundation

/// The realtime search protocol, as a typed value stream.
///
/// These cases mirror the web client's wire events (`block`, `update_block`,
/// `research_complete`, `message_end`, `error`) one-for-one, so the same backend
/// drives web and native with identical semantics (design.md §Networking). The
/// transport (WebSocket vs. SSE fallback) is irrelevant above this boundary — the
/// `SearchClient` always emits this shape.
public enum SearchEvent: Sendable, Equatable {
    /// The retrieved sources for the answer, delivered up front.
    case sources([Source])
    /// A new answer block begins (usually empty, then filled by `updateBlock`).
    case block(Block)
    /// Tokens appended to an existing block as they stream in.
    case updateBlock(id: Block.ID, appendText: String, citations: [Int])
    /// Retrieval + generation finished; the answer is final.
    case researchComplete
    /// The turn is fully closed (server will send nothing more).
    case messageEnd
    /// A terminal, user-presentable error for this search.
    case failed(String)
}
