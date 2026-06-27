import Foundation

/// How a search should be run — mirrors the web client's focus + optimization knobs.
public struct ModeConfig: Hashable, Sendable, Codable {
    /// The retrieval corpus / persona the backend should use.
    public enum Focus: String, Hashable, Sendable, Codable, CaseIterable, Identifiable {
        case all
        case academic
        case writing
        case youtube
        case reddit

        public var id: String { rawValue }

        public var title: String {
            switch self {
            case .all: "All"
            case .academic: "Academic"
            case .writing: "Writing"
            case .youtube: "YouTube"
            case .reddit: "Reddit"
            }
        }

        /// SF Symbol used by the focus picker.
        public var systemImage: String {
            switch self {
            case .all: "globe"
            case .academic: "graduationcap"
            case .writing: "pencil.and.outline"
            case .youtube: "play.rectangle"
            case .reddit: "bubble.left.and.bubble.right"
            }
        }
    }

    /// Trade latency for answer quality.
    public enum Optimization: String, Hashable, Sendable, Codable, CaseIterable, Identifiable {
        case speed
        case balanced
        case quality

        public var id: String { rawValue }
        public var title: String { rawValue.capitalized }
    }

    public var focus: Focus
    public var optimization: Optimization

    public init(focus: Focus = .all, optimization: Optimization = .balanced) {
        self.focus = focus
        self.optimization = optimization
    }

    public static let `default` = ModeConfig()
}
