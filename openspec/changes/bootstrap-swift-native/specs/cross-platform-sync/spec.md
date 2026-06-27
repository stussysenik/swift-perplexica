# cross-platform-sync

## ADDED Requirements

### Requirement: Server-authoritative cache projection
The client SHALL treat its local SwiftData store as a read cache projecting the
Phoenix hub's state, never as a second source of truth. On conflict, server state
wins.

#### Scenario: Pull and render
- **WHEN** the client fetches chats/messages from GraphQL
- **THEN** it upserts them into the SwiftData cache
- **AND** renders TCA state from the cache.

#### Scenario: Server wins on conflict
- **WHEN** a cached record and the server record disagree
- **THEN** the server record (by `updated_at`) overwrites the cache.

### Requirement: Offline read and queued search
The client SHALL allow reading cached content offline and SHALL queue a composed
search while offline, dispatching it on reconnect.

#### Scenario: Read offline
- **WHEN** the device has no network
- **THEN** previously cached chats, answers, and sources remain viewable.

#### Scenario: Queue a search offline
- **WHEN** the user submits a search while offline
- **THEN** the search is persisted to an offline queue
- **AND WHEN** connectivity returns
- **THEN** the queued search is dispatched and streamed.

### Requirement: Last-write-wins user-data edits
User-data edits (bookmark, archive, trash) SHALL reconcile by last-write-wins
keyed on the server `updated_at`, with no CRDT or multi-author merge logic.

#### Scenario: Edit reconciles on reconnect
- **WHEN** the user toggles a bookmark offline and reconnects
- **THEN** the edit is sent to the server and the authoritative result is cached.
