import Domain
import Foundation

/// A deterministic, realistically-paced `SearchClient` for previews, the offline
/// demo, and tests. It replays the `Fixtures` answer as if it were streaming:
/// sources first, then each block, then per-word token updates — exercising every
/// `SearchEvent` case and the feature's incremental rendering path.
public struct MockSearchClient: SearchClient {
    /// Scales all delays; set to `0` in tests for instant completion.
    public var speed: Double

    public init(speed: Double = 1.0) {
        self.speed = speed
    }

    public func startSearch(query: String, mode: ModeConfig) -> AsyncThrowingStream<SearchEvent, any Error> {
        let speed = self.speed
        return AsyncThrowingStream { continuation in
            let task = Task {
                func pause(_ ms: Int) async throws {
                    guard speed > 0 else { return }
                    try await Task.sleep(for: .milliseconds(Int(Double(ms) * speed)))
                }
                do {
                    try await pause(350)
                    continuation.yield(.sources(Fixtures.sources))

                    for block in Fixtures.answerBlocks {
                        try await pause(220)
                        var opening = block
                        opening.text = ""
                        opening.isStreaming = true
                        continuation.yield(.block(opening))

                        for word in block.text.split(separator: " ") {
                            try await pause(30)
                            continuation.yield(
                                .updateBlock(id: block.id, appendText: String(word) + " ", citations: block.citations)
                            )
                        }
                    }

                    continuation.yield(.researchComplete)
                    continuation.yield(.messageEnd)
                    continuation.finish()
                } catch is CancellationError {
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}

/// In-memory `LibraryClient` backed by `Fixtures`, for previews and the demo.
public struct MockLibraryClient: LibraryClient {
    public init() {}

    public func library() async throws -> [Chat] { Fixtures.library }

    public func chat(id: Chat.ID) async throws -> Chat {
        guard let chat = Fixtures.library.first(where: { $0.id == id }) else {
            throw MockError.notFound
        }
        return chat
    }

    public func setBookmark(_ isBookmarked: Bool, chatID: Chat.ID) async throws {
        // No-op: the demo keeps bookmark state in feature state (server is truth in prod).
    }

    enum MockError: Error { case notFound }
}
