# Design — wire-live-phoenix-runtime

## The seam already exists

The whole architecture was built around one inversion point: features depend on the
`SearchClient` / `LibraryClient` protocols, and `AppDependencies` is the single place a
concrete implementation is chosen. `SearchFeature.reduce` consumes an
`AsyncThrowingStream<SearchEvent, Error>` and never names a transport. So going live is:
(1) add concrete clients, (2) add a config-driven `AppDependencies.live`, (3) make
`SearchEvent` faithfully represent the wire. Nothing in the reducer or views changes.

```
AppConfiguration (env / Info.plist)
        │  baseURL, transport flag, (bearer via Keychain)
        ▼
AppDependencies.live ───┬── RealtimeSearchClient ──► SearchClient  (unchanged callers)
                        └── LiveLibraryClient (GraphQLClient) ──► LibraryClient
   .demo (default) ─────┬── MockSearchClient
                        └── MockLibraryClient
```

## The wire contract (from `apps/phoenix/.../schema/search_types.ex`)

`start_search(query, chat_id, message_id, optimization_mode, sources, history)` returns
`{ session_id, status }`. The client then subscribes:

```graphql
subscription { search_updated(session_id: $id) {
  type block block_id patch data emitted_at_ms step elapsed_ms } }
```

`type ∈ { block, update_block, research_complete, message_end, error }`. `block` is a JSON
object `{ type, id, data }` with `type ∈ { text, source, research, suggestion, widget }`.
`update_block` carries a **RFC-6902** `patch` array against the named `block_id`. `step`
(`classifier` | `researcher` | `stream_answer` | …), `elapsed_ms`, and `emitted_at_ms`
appear on emitted events for the progress timeline. SSE (`GET /api/sse/search/:id`) frames
the identical JSON payloads as `event:`/`data:` lines.

Two notable facts that drive the model changes:
- **`chat_id` and `message_id` are client-generated** and passed into `start_search`; the
  client owns these ids before the stream starts.
- **Sources are blocks** (`type: "source"`) interleaved in the stream — not a separate
  up-front array.

## Event-model reconciliation

Current `SearchEvent` (`Networking/SearchEvent.swift`) is close but diverges in three
ways; the change aligns it:

| Today | Real wire | Resolution |
|---|---|---|
| `sources([Source])` up front | `block` with `type:"source"` | Drop the bespoke case; sources arrive as source-blocks appended like any block |
| `updateBlock(id, appendText, citations)` | `update_block` with RFC-6902 `patch` | Replace append semantics with a small JSON-patch applier over the block's `data` |
| no progress fields | `step`, `elapsed_ms`, `emitted_at_ms` | Carry them on events; project into `SearchState` for the loading timeline |

`Block` grows a `kind` (`text` | `source` | `research` | `suggestion` | `widget`). Per the
proposal's open question, `text` and `source` are first-class (they render today); the rest
are typed-but-opaque `data` until their views exist. `apply(event:)` in `SearchFeature`
gains a patch path; `finalizeStreaming` is unaffected. The mock replays the real shapes
(source-blocks + patched text) so previews exercise the same path as production.

A minimal RFC-6902 applier (the ops the backend actually emits — `replace`, `add` on
`/data` and `/citations/-`) lives in `Networking`; full JSON-Patch is not needed and would
be over-built. Decoding + patch application are unit-tested against captured fixtures.

## Transport

`RealtimeSearchClient.startSearch` runs the GraphQL `start_search` mutation (via
`GraphQLClient`), then opens the Absinthe subscription on a `URLSessionWebSocketTask`,
decoding each `search_updated` payload into a `SearchEvent` yielded on the stream.
`continuation.onTermination` cancels the socket — matching `MockSearchClient`'s contract,
so cancellation already works. On WS connect failure or abnormal close it transparently
opens the SSE stream and yields the identical events; the consumer cannot tell which
transport served the answer.

## Configuration & auth

`AppConfiguration` resolves `baseURL` (and an optional `forceTransport`) from, in order:
a launch/Info.plist key (injected from `.env` at build, never a committed secret), then a
debug default. When unset, `AppDependencies` returns `.demo` — the app is always runnable.
`AuthFeature` drives `ASWebAuthenticationSession` (Sign in with Apple + GitHub OAuth, PKCE),
posts the verified identity to the backend `/auth/native/token`, and stores the returned
bearer in the Keychain (`AfterFirstUnlockThisDeviceOnly`). `GraphQLClient.tokenProvider`
(already a seam) reads it; the WS/SSE clients attach it to connect params. This is the
client half of the cross-repo contract in `add-native-client-auth`.

## Trade-offs

- **Conform the client to the wire, don't fork the protocol.** Phoenix is the source of
  truth and the web client already speaks this exact shape; a native-friendly projection
  would be a second contract to maintain. The cost is the one-time `SearchEvent` change.
- **Demo-default config.** Slightly more branching in `AppDependencies`, bought back by an
  app that never fails to launch and previews that need no backend.
- **Partial RFC-6902.** Implement only the emitted ops; revisit if the backend's patch
  vocabulary widens (guarded by the fixture tests).
