/// A description of side-effect work a reducer wants performed, returned as a
/// value so reducers stay pure and synchronously testable. Mirrors the shape of
/// TCA's `Effect` (run / cancel / none) without the dependency — enough to model
/// "UI = projection of state" with cancellable async streams.
///
/// `id` keys long-running effects (a streaming search) so a new run cancels the
/// previous one and `.cancel(id:)` can tear it down explicitly. Ids are `String`
/// to stay trivially `Sendable` under strict concurrency.
public struct Effect<Action: Sendable>: Sendable {
    enum Operation: Sendable {
        case none
        case run(id: String?, operation: @Sendable (Send<Action>) async -> Void)
        case cancel(id: String)
    }

    let operation: Operation

    /// Do nothing.
    public static var none: Effect { Effect(operation: .none) }

    /// Run async work that can feed actions back into the store via `send`.
    /// Passing the same `id` again cancels the in-flight run first.
    public static func run(
        id: String? = nil,
        _ operation: @escaping @Sendable (Send<Action>) async -> Void
    ) -> Effect {
        Effect(operation: .run(id: id, operation: operation))
    }

    /// Cancel a running effect previously started with this `id`.
    public static func cancel(id: String) -> Effect {
        Effect(operation: .cancel(id: id))
    }
}
