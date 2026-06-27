import Networking

/// The app's composition root: the one place concrete clients are chosen. Views
/// and features depend only on the `SearchClient` / `LibraryClient` protocols, so
/// switching the demo mocks for the live GraphQL + WebSocket/SSE stack (plus a
/// Keychain-backed token provider) happens here and nowhere else.
struct AppDependencies {
    var searchClient: any SearchClient
    var libraryClient: any LibraryClient

    /// Offline demo wiring.
    static let demo = AppDependencies(
        searchClient: MockSearchClient(),
        libraryClient: MockLibraryClient()
    )
}
