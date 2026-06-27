import Foundation

/// A cited web source backing part of an answer.
///
/// Sources are the heart of Perplexica's "source-traceable" promise: every claim
/// in an answer can point back to one of these. `ordinal` is the 1-based citation
/// number rendered inline (e.g. the `[3]` chip) and used to resolve `Block`
/// citations to their source.
public struct Source: Identifiable, Hashable, Sendable, Codable {
    public typealias ID = Identifier<Source>

    public let id: ID
    /// 1-based citation index as shown to the reader.
    public let ordinal: Int
    public let title: String
    public let url: URL
    /// Short extract the retrieval step matched against the query.
    public let snippet: String?
    public let faviconURL: URL?
    public let publishedAt: Date?

    public init(
        id: ID,
        ordinal: Int,
        title: String,
        url: URL,
        snippet: String? = nil,
        faviconURL: URL? = nil,
        publishedAt: Date? = nil
    ) {
        self.id = id
        self.ordinal = ordinal
        self.title = title
        self.url = url
        self.snippet = snippet
        self.faviconURL = faviconURL
        self.publishedAt = publishedAt
    }

    /// Display host, e.g. `en.wikipedia.org`, for compact source chips.
    public var host: String {
        url.host() ?? url.absoluteString
    }
}
