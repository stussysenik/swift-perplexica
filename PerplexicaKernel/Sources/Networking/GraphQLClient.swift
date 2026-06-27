import Foundation

/// Errors the transport can surface, kept `Sendable` and free of nested `Error`
/// existentials so they cross actor boundaries and pattern-match cleanly at call
/// sites (e.g. map `.unauthorized` → re-auth, `.graphQL` → user message).
public enum GraphQLClientError: Error, Sendable, Equatable {
    case transport(code: Int)        // URLError.Code.rawValue
    case http(status: Int)
    case unauthorized                // 401 — token expired/invalid
    case graphQL(messages: [String]) // server returned a non-empty `errors` array
    case decoding(description: String)
    case noData
}

/// A request body: a query/mutation string plus typed variables. Generic over
/// `Variables` so the compiler checks the shape of each operation's inputs.
public struct GraphQLRequest<Variables: Encodable & Sendable>: Sendable {
    public let query: String
    public let operationName: String?
    public let variables: Variables

    public init(query: String, operationName: String? = nil, variables: Variables) {
        self.query = query
        self.operationName = operationName
        self.variables = variables
    }
}

/// Convenience for operations that take no variables.
public struct NoVariables: Encodable, Sendable {
    public init() {}
}

/// Minimal GraphQL-over-HTTP client on `URLSession`.
///
/// Deliberately tiny: one `execute` method, bearer auth injected through an async
/// `tokenProvider` closure (the seam to the Keychain-backed token store in the
/// security layer — this module never touches the Keychain itself), and a typed
/// error surface. The realtime path lives in a separate `RealtimeClient`
/// (WebSocket + SSE); this covers queries and mutations.
public struct GraphQLClient: Sendable {
    private let endpoint: URL
    private let session: URLSession
    private let tokenProvider: @Sendable () async -> String?

    public init(
        endpoint: URL,
        session: URLSession = .shared,
        tokenProvider: @escaping @Sendable () async -> String? = { nil }
    ) {
        self.endpoint = endpoint
        self.session = session
        self.tokenProvider = tokenProvider
    }

    public func execute<Response: Decodable, Variables: Encodable & Sendable>(
        _ request: GraphQLRequest<Variables>,
        as: Response.Type = Response.self
    ) async throws -> Response {
        var urlRequest = URLRequest(url: endpoint)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")
        if let token = await tokenProvider() {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        do {
            urlRequest.httpBody = try JSONEncoder().encode(Body(
                query: request.query, operationName: request.operationName, variables: request.variables
            ))
        } catch {
            throw GraphQLClientError.decoding(description: "encoding variables: \(error)")
        }

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch let urlError as URLError {
            throw GraphQLClientError.transport(code: urlError.errorCode)
        }

        if let http = response as? HTTPURLResponse {
            if http.statusCode == 401 { throw GraphQLClientError.unauthorized }
            guard (200..<300).contains(http.statusCode) else {
                throw GraphQLClientError.http(status: http.statusCode)
            }
        }

        let envelope: Envelope<Response>
        do {
            envelope = try JSONDecoder().decode(Envelope<Response>.self, from: data)
        } catch {
            throw GraphQLClientError.decoding(description: "\(error)")
        }

        if let errors = envelope.errors, !errors.isEmpty {
            throw GraphQLClientError.graphQL(messages: errors.map(\.message))
        }
        guard let value = envelope.data else { throw GraphQLClientError.noData }
        return value
    }

    // MARK: Wire shapes

    private struct Body<Variables: Encodable>: Encodable {
        let query: String
        let operationName: String?
        let variables: Variables
    }

    private struct Envelope<Data: Decodable>: Decodable {
        let data: Data?
        let errors: [GraphQLErrorPayload]?
    }

    private struct GraphQLErrorPayload: Decodable {
        let message: String
    }
}
