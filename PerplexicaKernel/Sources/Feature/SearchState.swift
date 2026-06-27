import Domain

/// Everything the search screen renders, and nothing it doesn't. A view is a pure
/// function of this value.
public struct SearchState: Equatable, Sendable {
    /// Coarse lifecycle, drives which UI surface shows (composer / skeleton /
    /// answer / error).
    public enum Phase: Equatable, Sendable {
        case idle        // composer, no active search
        case searching   // submitted, awaiting first event (skeleton + typing dots)
        case streaming   // events arriving, answer building
        case complete
        case failed
    }

    public var query: String
    public var mode: ModeConfig
    public var phase: Phase
    public var sources: [Source]
    public var blocks: [Block]
    public var errorMessage: String?

    public init(
        query: String = "",
        mode: ModeConfig = .default,
        phase: Phase = .idle,
        sources: [Source] = [],
        blocks: [Block] = [],
        errorMessage: String? = nil
    ) {
        self.query = query
        self.mode = mode
        self.phase = phase
        self.sources = sources
        self.blocks = blocks
        self.errorMessage = errorMessage
    }

    public var canSubmit: Bool {
        !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && phase != .searching && phase != .streaming
    }

    public var isWorking: Bool { phase == .searching || phase == .streaming }
}
