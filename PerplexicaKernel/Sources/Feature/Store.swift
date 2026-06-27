import Observation
import SwiftUI

/// The runtime that ties state, a reducer, and effects together.
///
/// `@Observable` + `@MainActor` means SwiftUI views observe `state` directly and
/// only re-render on the properties they actually read. Views call `send(_:)`;
/// they never mutate state. That one-way flow is what makes the UI a pure
/// projection of state — the architecture goal from design.md, achieved natively
/// with no third-party framework.
@MainActor
@Observable
public final class Store<State, Action: Sendable> {
    public private(set) var state: State

    private let reducer: (inout State, Action) -> Effect<Action>
    private var inFlight: [String: Task<Void, Never>] = [:]

    public init(
        initialState: State,
        reducer: @escaping (inout State, Action) -> Effect<Action>
    ) {
        self.state = initialState
        self.reducer = reducer
    }

    public func send(_ action: Action) {
        let effect = reducer(&state, action)
        switch effect.operation {
        case .none:
            break

        case let .cancel(id):
            inFlight[id]?.cancel()
            inFlight[id] = nil

        case let .run(id, operation):
            if let id { inFlight[id]?.cancel() }
            let send = Send<Action> { [weak self] action in
                Task { @MainActor in self?.send(action) }
            }
            let task = Task { [weak self] in
                await operation(send)
                if let id { self?.inFlight[id] = nil }
            }
            if let id { inFlight[id] = task }
        }
    }

    /// A two-way binding into `state` whose writes route through `send`, so even
    /// text fields obey the unidirectional flow.
    public func binding<Value>(
        _ keyPath: KeyPath<State, Value>,
        send action: @escaping (Value) -> Action
    ) -> Binding<Value> {
        Binding(
            get: { self.state[keyPath: keyPath] },
            set: { self.send(action($0)) }
        )
    }
}
