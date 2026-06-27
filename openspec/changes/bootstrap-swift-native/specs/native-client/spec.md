# native-client

## ADDED Requirements

### Requirement: Multiplatform native client
The system SHALL provide a single SwiftUI application targeting iOS, iPadOS, and
macOS, with domain logic and state in a platform-agnostic `PerplexicaKernel`
package and views as pure projections of TCA state.

#### Scenario: Adaptive navigation per platform
- **WHEN** the app launches on iPhone
- **THEN** it presents a `NavigationStack`-based layout
- **AND WHEN** it launches on iPad or macOS
- **THEN** it presents a `NavigationSplitView` (library / chat / sources).

#### Scenario: Kernel is headless-testable
- **WHEN** the `PerplexicaKernel` package is built for testing
- **THEN** it compiles without UIKit/AppKit and its reducers run in unit tests
  with no UI host.

### Requirement: Realtime streaming search with transport fallback
The client SHALL stream search results from the Phoenix hub over a WebSocket
Absinthe subscription, falling back to the SSE endpoint when the WebSocket
connection fails, applying events as RFC-6902 patches to state.

#### Scenario: WebSocket succeeds
- **WHEN** a search starts and the WebSocket connects
- **THEN** `block`, `update_block`, `research_complete`, and `message_end` events
  render incrementally into the active session.

#### Scenario: WebSocket blocked by a proxy
- **WHEN** the WebSocket handshake fails
- **THEN** the client transparently subscribes to `/api/sse/search/:id`
- **AND** renders the identical event stream without user-visible error.
