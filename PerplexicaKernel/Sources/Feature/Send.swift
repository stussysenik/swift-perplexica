/// The handle an `Effect` uses to dispatch follow-up actions back into the store.
/// Callable as a function (`send(.event(e))`). No-ops once the surrounding task is
/// cancelled, so a torn-down stream can't mutate state after the fact.
public struct Send<Action: Sendable>: Sendable {
    private let handler: @Sendable (Action) -> Void

    init(handler: @escaping @Sendable (Action) -> Void) {
        self.handler = handler
    }

    public func callAsFunction(_ action: Action) {
        guard !Task.isCancelled else { return }
        handler(action)
    }
}
