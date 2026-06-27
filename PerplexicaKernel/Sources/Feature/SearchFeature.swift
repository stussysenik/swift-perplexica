import Domain
import Networking

/// The search reducer. Holds the `SearchClient` seam, owns the streaming effect,
/// and applies `SearchEvent`s to state exactly as the web client applies its wire
/// events — so the two stay behaviourally identical.
public struct SearchFeature: Sendable {
    private let client: any SearchClient

    /// Cancellation id for the in-flight search stream.
    static let streamID = "search.stream"

    public init(client: any SearchClient) {
        self.client = client
    }

    public func reduce(into state: inout SearchState, action: SearchAction) -> Effect<SearchAction> {
        switch action {
        case let .queryChanged(text):
            state.query = text
            return .none

        case let .modeChanged(mode):
            state.mode = mode
            return .none

        case .submit:
            guard state.canSubmit else { return .none }
            let query = state.query.trimmingCharacters(in: .whitespacesAndNewlines)
            let mode = state.mode
            state.phase = .searching
            state.sources = []
            state.blocks = []
            state.errorMessage = nil
            let client = self.client
            return .run(id: Self.streamID) { send in
                do {
                    for try await event in client.startSearch(query: query, mode: mode) {
                        send(.event(event))
                    }
                    send(.streamFinished)
                } catch is CancellationError {
                    // Torn down intentionally; leave state as-is.
                } catch {
                    send(.streamFailed(error.localizedDescription))
                }
            }

        case .cancel:
            if state.isWorking { state.phase = state.blocks.isEmpty ? .idle : .complete }
            finalizeStreaming(&state)
            return .cancel(id: Self.streamID)

        case .clear:
            state = SearchState(mode: state.mode)
            return .cancel(id: Self.streamID)

        case let .event(event):
            apply(event, to: &state)
            return .none

        case .streamFinished:
            if state.phase == .streaming || state.phase == .searching {
                state.phase = .complete
            }
            finalizeStreaming(&state)
            return .none

        case let .streamFailed(message):
            state.phase = .failed
            state.errorMessage = message
            finalizeStreaming(&state)
            return .none
        }
    }

    private func apply(_ event: SearchEvent, to state: inout SearchState) {
        switch event {
        case let .sources(sources):
            state.sources = sources
            if state.phase == .searching { state.phase = .streaming }

        case let .block(block):
            state.blocks.append(block)
            state.phase = .streaming

        case let .updateBlock(id, appendText, citations):
            guard let index = state.blocks.firstIndex(where: { $0.id == id }) else { return }
            state.blocks[index].text += appendText
            if !citations.isEmpty { state.blocks[index].citations = citations }
            state.blocks[index].isStreaming = true

        case .researchComplete:
            finalizeStreaming(&state)

        case .messageEnd:
            state.phase = .complete
            finalizeStreaming(&state)

        case let .failed(message):
            state.phase = .failed
            state.errorMessage = message
            finalizeStreaming(&state)
        }
    }

    private func finalizeStreaming(_ state: inout SearchState) {
        for index in state.blocks.indices {
            state.blocks[index].isStreaming = false
        }
    }
}

extension Store where State == SearchState, Action == SearchAction {
    /// Builds a ready-to-use search store wired to a `SearchClient`.
    public static func search(client: any SearchClient) -> Store<SearchState, SearchAction> {
        let feature = SearchFeature(client: client)
        return Store(initialState: SearchState()) { state, action in
            feature.reduce(into: &state, action: action)
        }
    }
}
