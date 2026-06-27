import Domain
import Networking

/// Library reducer. Loads chats through the `LibraryClient` seam and applies
/// optimistic bookmark toggles (instant UI, server reconciles) — the last-write-
/// wins posture from design.md, where the server stays the source of truth.
public struct LibraryFeature: Sendable {
    private let client: any LibraryClient

    static let loadID = "library.load"

    public init(client: any LibraryClient) {
        self.client = client
    }

    public func reduce(into state: inout LibraryState, action: LibraryAction) -> Effect<LibraryAction> {
        switch action {
        case .task:
            state.isLoading = true
            state.errorMessage = nil
            let client = self.client
            return .run(id: Self.loadID) { send in
                do {
                    send(.loaded(try await client.library()))
                } catch {
                    send(.loadFailed(error.localizedDescription))
                }
            }

        case let .loaded(chats):
            state.chats = chats
            state.isLoading = false
            return .none

        case let .loadFailed(message):
            state.isLoading = false
            state.errorMessage = message
            return .none

        case let .filterChanged(filter):
            state.filter = filter
            return .none

        case let .toggleBookmark(id):
            guard let index = state.chats.firstIndex(where: { $0.id == id }) else { return .none }
            let newValue = !state.chats[index].isBookmarked
            state.chats[index].isBookmarked = newValue   // optimistic
            let client = self.client
            return .run { _ in
                try? await client.setBookmark(newValue, chatID: id)
            }
        }
    }
}

extension Store where State == LibraryState, Action == LibraryAction {
    public static func library(client: any LibraryClient) -> Store<LibraryState, LibraryAction> {
        let feature = LibraryFeature(client: client)
        return Store(initialState: LibraryState()) { state, action in
            feature.reduce(into: &state, action: action)
        }
    }
}
