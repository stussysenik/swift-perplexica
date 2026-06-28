# wire-live-phoenix-runtime

## Why

`bootstrap-swift-native` designed and scaffolded the client and its demo: the app
builds on all three platforms and runs end-to-end on in-memory mocks
(`AppDependencies.demo` → `MockSearchClient` / `MockLibraryClient` over `Fixtures`).
What it does **not** do is talk to the real backend. To be a working runtime against
Perplexica — the thing you can sign into and search live — three gaps remain:

1. **No live transport.** Only mocks exist. `GraphQLClient` is written but unused, and
   there is no realtime client at all (no WebSocket Absinthe subscription, no SSE).
2. **No configuration seam.** `AppDependencies.demo` is hardcoded; nothing reads an
   endpoint or token, so there is nowhere for a `.env`/build setting to land.
3. **The event model has drifted from the wire.** The client assumes sources arrive
   up front (`SearchEvent.sources([Source])`) and that answer text is appended
   (`updateBlock(appendText:)`). The real Phoenix `search_event` instead streams
   **typed blocks** (`text` | `source` | `research` | `suggestion` | `widget`), mutates
   them with **RFC-6902 JSON patches** (`patch`), and carries `step` / `elapsed_ms` /
   `emitted_at_ms` instrumentation that drives time-quantified loading ("Failed in
   classifier after 4.2s"). Decoding the live stream as-is would lose sources and the
   progress timeline.

SurrealDB — the backend's in-flight datastore migration (`migrate-v2-architecture`
Phase 3) — does **not** affect this client: Surreal sits behind Phoenix, and the API
contract stays GraphQL + Channels + SSE. This change is about conforming the client to
that existing contract and going live, not about Surreal.

## What Changes

- **NEW** `RealtimeSearchClient` — a live `SearchClient` over `URLSessionWebSocketTask`
  (Absinthe `search_updated` subscription), with transparent fallback to
  `GET /api/sse/search/:id`. Emits the same `SearchEvent` stream the features already
  consume, so the reducer is untouched.
- **MODIFIED** `SearchEvent` / `Block` model — reconcile to the real wire: typed block
  kinds, RFC-6902 patch application (replacing append-only `updateBlock`), sources as
  inline `source` blocks, and `step` / `elapsed_ms` / `emitted_at_ms` surfaced into
  `SearchState` for a live progress timeline. Mocks updated to replay the real shape.
- **NEW** live `LibraryClient` over `GraphQLClient` — `chats` / `chat` / `messages` /
  bookmarks and the chat-lifecycle mutations (archive / trash / restore / purge), and
  `start_search` with client-generated `chat_id` / `message_id`.
- **NEW** `AppConfiguration` + `AppDependencies.live` — read the backend base URL (and a
  transport flag) from the environment / Info.plist; select `.demo` vs `.live`. **Demo
  stays the default** when nothing is configured, so previews and offline launches keep
  working untouched.
- **NEW** `AuthFeature` — Sign in with Apple **and** GitHub OAuth via
  `ASWebAuthenticationSession` (PKCE), exchanging the verified identity for the backend
  bearer; token stored in the Keychain and injected into `GraphQLClient.tokenProvider`
  and the WS/SSE connect params. Sign-out clears the Keychain.
- Mocks are retained as the previews/tests/demo path — not deleted.

## Impact

- **Affected specs (this repo):** `native-client` (live transport + config seam +
  reconciled event model), `native-security` (OAuth + Sign in with Apple + Keychain).
- **Cross-repo dependency (blocking):** the Phoenix backend must expose native bearer
  auth — tracked as `add-native-client-auth` in the `Perplexica` repo. `AuthFeature` and
  authenticated live transport cannot land before it.
- **No risk to the demo.** Because `.demo` stays the default and the reducer/UI are
  unchanged, the live wiring is additive; the app keeps building and running on mocks
  throughout.
- **Lineage.** This operationalizes `bootstrap-swift-native` §§2.3, 3, 4.1 into shipped
  runtime wiring; that change stays the design-of-record. Public launch still inherits
  the `Perplexica` `close-production-gaps` gate.

## Open Questions

- **Block-model surface.** Whether to model every block kind as a first-class Swift type
  now, or keep `research` / `suggestion` / `widget` as a typed-but-opaque payload until
  their UIs are designed. Recommendation: first-class `text` and `source` (the answer +
  citations the UI renders today), typed-opaque for the rest, expanded as views land.
- **SSE fallback trigger.** Exact signal to degrade WS → SSE (handshake failure vs.
  N-second silence vs. explicit close). Recommendation: fall back on connect failure or
  abnormal close; keep it observable so we can tune without a protocol change.
