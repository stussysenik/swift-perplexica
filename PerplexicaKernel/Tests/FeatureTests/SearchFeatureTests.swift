import Domain
import Foundation
import Networking
import Testing
@testable import Feature

@MainActor
@Suite("SearchFeature")
struct SearchFeatureTests {
    /// Drives a full search to completion against the instant mock and asserts the
    /// streamed answer landed in state.
    @Test("A submitted search streams to a complete answer")
    func streamsToCompletion() async throws {
        let store = Store.search(client: MockSearchClient(speed: 0))
        store.send(.queryChanged("hello"))
        #expect(store.state.canSubmit)

        store.send(.submit)
        try await untilComplete(store)

        #expect(store.state.phase == .complete)
        #expect(store.state.sources == Fixtures.sources)
        #expect(store.state.blocks.count == Fixtures.answerBlocks.count)
        #expect(store.state.blocks.allSatisfy { !$0.isStreaming })
        // Streamed text reconstructs the fixture answer (trimming the trailing space).
        for (rendered, expected) in zip(store.state.blocks, Fixtures.answerBlocks) {
            #expect(rendered.text.trimmingCharacters(in: .whitespaces) == expected.text)
        }
    }

    @Test("Empty query cannot be submitted")
    func emptyQueryGuard() {
        let store = Store.search(client: MockSearchClient(speed: 0))
        store.send(.queryChanged("   "))
        #expect(!store.state.canSubmit)
        store.send(.submit)
        #expect(store.state.phase == .idle)
    }

    @Test("Clear resets to idle and keeps the selected mode")
    func clearResets() async throws {
        let store = Store.search(client: MockSearchClient(speed: 0))
        store.send(.modeChanged(ModeConfig(focus: .academic, optimization: .quality)))
        store.send(.queryChanged("hello"))
        store.send(.submit)
        try await untilComplete(store)

        store.send(.clear)
        #expect(store.state.phase == .idle)
        #expect(store.state.blocks.isEmpty)
        #expect(store.state.mode.focus == .academic)
    }

    @Test("updateBlock appends only to the matching block")
    func updateBlockAppends() {
        let store = Store.search(client: MockSearchClient(speed: 0))
        store.send(.event(.block(Block(id: "b1", text: "", isStreaming: true))))
        store.send(.event(.updateBlock(id: "b1", appendText: "Hello ", citations: [1])))
        store.send(.event(.updateBlock(id: "b1", appendText: "world", citations: [1])))
        store.send(.event(.updateBlock(id: "missing", appendText: "ignored", citations: [])))

        #expect(store.state.blocks.count == 1)
        #expect(store.state.blocks[0].text == "Hello world")
        #expect(store.state.blocks[0].citations == [1])
    }

    /// Polls state on the main actor until the search settles (mock is instant, so
    /// this resolves almost immediately) or a generous timeout elapses.
    private func untilComplete(_ store: Store<SearchState, SearchAction>) async throws {
        for _ in 0..<2_000 {
            if store.state.phase == .complete || store.state.phase == .failed { return }
            try await Task.sleep(for: .milliseconds(2))
        }
        Issue.record("search did not complete in time (phase: \(store.state.phase))")
    }
}
