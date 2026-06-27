import Foundation

/// A phantom-typed identifier.
///
/// Using `Identifier<Chat>` instead of a bare `String` makes the type system
/// reject mixing a chat id with a message id at compile time — a cheap, zero-cost
/// guardrail that scales as the domain grows. The backend emits GraphQL global
/// ids as opaque strings, so the raw representation stays a `String`.
///
/// ```swift
/// let chat: Chat.ID = "chat_123"          // ExpressibleByStringLiteral
/// func open(_ id: Chat.ID) { … }
/// open(message.id)                         // ❌ compile error — wrong owner
/// ```
public struct Identifier<Owner>: Hashable, Sendable, Codable, RawRepresentable {
    public let rawValue: String

    public init(_ rawValue: String) { self.rawValue = rawValue }
    public init(rawValue: String) { self.rawValue = rawValue }

    /// Decodes from a bare JSON string (the GraphQL wire shape), not a keyed object.
    public init(from decoder: any Decoder) throws {
        rawValue = try decoder.singleValueContainer().decode(String.self)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

extension Identifier: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) { self.init(value) }
}

extension Identifier: CustomStringConvertible {
    public var description: String { rawValue }
}
