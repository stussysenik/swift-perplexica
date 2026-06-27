import Domain
import Networking
import Testing
@testable import Feature

@MainActor
@Suite("LibraryFeature")
struct LibraryFeatureTests {
    @Test("task loads chats from the client")
    func loadsChats() async throws {
        let store = Store.library(client: MockLibraryClient())
        store.send(.task)
        for _ in 0..<500 where store.state.isLoading {
            try await Task.sleep(for: .milliseconds(2))
        }
        #expect(!store.state.isLoading)
        #expect(store.state.chats.count == Fixtures.library.count)
    }

    @Test("Bookmarked filter shows only saved, non-archived chats")
    func bookmarkFilter() {
        let store = Store.library(client: MockLibraryClient())
        store.send(.loaded(Fixtures.library))
        store.send(.filterChanged(.bookmarked))
        #expect(store.state.visibleChats.allSatisfy { $0.isBookmarked })
        #expect(store.state.visibleChats.count == Fixtures.library.filter { $0.isBookmarked && !$0.isArchived }.count)
    }

    @Test("toggleBookmark optimistically flips state")
    func optimisticBookmark() {
        let store = Store.library(client: MockLibraryClient())
        store.send(.loaded(Fixtures.library))
        let target = Fixtures.library[0]
        let before = target.isBookmarked
        store.send(.toggleBookmark(target.id))
        let after = store.state.chats.first { $0.id == target.id }?.isBookmarked
        #expect(after == !before)
    }

    @Test("visibleChats sorts most-recent-first")
    func sortedByRecency() {
        let store = Store.library(client: MockLibraryClient())
        store.send(.loaded(Fixtures.library))
        let dates = store.state.visibleChats.map(\.updatedAt)
        #expect(dates == dates.sorted(by: >))
    }
}
