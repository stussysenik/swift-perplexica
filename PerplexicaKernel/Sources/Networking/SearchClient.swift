import Domain

/// Streaming search contract. A single method returns a typed async stream of
/// `SearchEvent`s; cancelling the consuming task tears the underlying transport
/// down via the stream's termination handler.
///
/// Defining this as a protocol (not a concrete class) is the seam that lets the
/// app run on `MockSearchClient` for previews/demo/offline and swap in the live
/// WebSocket/SSE client without the feature layer changing a line — the
/// dependency-inversion point the whole architecture hinges on.
public protocol SearchClient: Sendable {
    func startSearch(query: String, mode: ModeConfig) -> AsyncThrowingStream<SearchEvent, any Error>
}

/// Library / chat persistence contract (GraphQL CRUD behind the scenes).
public protocol LibraryClient: Sendable {
    func library() async throws -> [Chat]
    func chat(id: Chat.ID) async throws -> Chat
    func setBookmark(_ isBookmarked: Bool, chatID: Chat.ID) async throws
}
