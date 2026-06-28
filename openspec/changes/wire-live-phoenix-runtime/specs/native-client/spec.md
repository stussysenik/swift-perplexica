# native-client

## ADDED Requirements

### Requirement: Live Phoenix transport with config-driven selection
The client SHALL provide a live `SearchClient` and `LibraryClient` that talk to the
Phoenix hub (GraphQL for CRUD, an Absinthe WebSocket subscription for streaming search,
SSE as fallback), selected through a single configuration seam. When no backend is
configured, the client SHALL default to the offline demo (mock) clients so the app always
launches.

#### Scenario: Configured backend uses live clients
- **WHEN** a backend base URL is configured (via the environment / Info.plist)
- **THEN** `AppDependencies.live` wires the real GraphQL + WebSocket/SSE clients
- **AND** the search and library features stream from the live backend unchanged.

#### Scenario: Unconfigured backend falls back to demo
- **WHEN** no backend base URL is configured
- **THEN** the app launches on the mock clients with `Fixtures` data
- **AND** previews and offline use keep working with no backend and no error.

#### Scenario: WebSocket degrades to SSE transparently
- **WHEN** the Absinthe WebSocket fails to connect or closes abnormally mid-search
- **THEN** the client subscribes to `GET /api/sse/search/:id`
- **AND** yields the identical `SearchEvent` stream with no user-visible error.

### Requirement: Event model conforms to the Phoenix wire
The client's search event and block model SHALL represent the real `search_event` wire:
typed blocks (`text`, `source`, `research`, `suggestion`, `widget`), incremental
mutation via RFC-6902 JSON patches, sources delivered as inline `source` blocks, and the
`step` / `elapsed_ms` / `emitted_at_ms` instrumentation projected into search state.

#### Scenario: Typed blocks render incrementally
- **WHEN** the stream emits a `block` event with a typed payload
- **THEN** the client appends it as that kind, rendering `text` and `source` blocks
- **AND** carries `research` / `suggestion` / `widget` payloads without dropping them.

#### Scenario: update_block applies as an RFC-6902 patch
- **WHEN** an `update_block` event arrives with a `patch` array for a `block_id`
- **THEN** the client applies the patch to that block's data (not an append)
- **AND** the resulting answer text matches what the web client renders for the same stream.

#### Scenario: Sources arrive as source blocks
- **WHEN** the stream emits a block with `type: "source"`
- **THEN** the client surfaces it as a citation source
- **AND** does not depend on a separate up-front sources array.

#### Scenario: Progress instrumentation drives loading feedback
- **WHEN** events carry `step` and `elapsed_ms`
- **THEN** search state exposes the current stage and elapsed time
- **AND** a failed search can report the failing stage and its elapsed time
  (e.g. "Failed in classifier after 4.2s").

### Requirement: Client-owned chat and message identifiers
The client SHALL generate the `chat_id` and `message_id` it submits to `start_search`, so
the conversation identity is established before the stream begins.

#### Scenario: start_search carries client-generated ids
- **WHEN** the user submits a query
- **THEN** the client generates `chat_id` and `message_id` and passes them to `start_search`
- **AND** subscribes to the returned `session_id` for the streamed answer.
