# Tasks — wire-live-phoenix-runtime

> Takes the client from mocks-only demo to a live runtime against Phoenix. The demo
> path (`AppDependencies.demo`) stays the default and stays working at every step.
> Items marked **[backend]** depend on `add-native-client-auth` in the `Perplexica` repo.

## 0. Prerequisites (cross-repo, blocking)
- [ ] 0.1 **[backend]** `add-native-client-auth`: `/auth/native/token` + bearer accepted on
  GraphQL/WS/SSE. Authenticated live transport is blocked until this lands.

## 1. Event-model reconciliation (no transport yet)
- [ ] 1.1 Add `Block.kind` (`text` | `source` | `research` | `suggestion` | `widget`);
  `text` + `source` first-class, the rest typed-opaque `data`.
- [ ] 1.2 Replace `SearchEvent.sources([Source])` with `source` blocks; replace
  `updateBlock(appendText:)` with an RFC-6902 `patch` case.
- [ ] 1.3 Minimal RFC-6902 applier in `Networking` (`replace`/`add` on `/data`,
  `/citations/-`); unit-tested against captured wire fixtures.
- [ ] 1.4 Carry `step` / `elapsed_ms` / `emitted_at_ms` on events; project into
  `SearchState` for a live progress timeline. Update `SearchFeature.apply` (+ tests).
- [ ] 1.5 Update `MockSearchClient` to replay the real shapes (source-blocks + patched
  text + progress fields) so previews exercise the production path.

## 2. Live transport
- [ ] 2.1 `RealtimeSearchClient`: `start_search` mutation via `GraphQLClient`, then the
  Absinthe `search_updated` subscription over `URLSessionWebSocketTask`; decode → yield
  `SearchEvent`; cancel the socket on stream termination.
- [ ] 2.2 SSE fallback (`GET /api/sse/search/:id`) emitting identical events; transparent
  degrade on WS connect failure / abnormal close.
- [ ] 2.3 `LiveLibraryClient` over `GraphQLClient`: `chats` / `chat` / `messages` /
  bookmarks + lifecycle mutations (archive/trash/restore/purge); `start_search` with
  client-generated `chat_id` / `message_id`.
- [ ] 2.4 Tests: event decoding, patch application, WS→SSE fallback, library CRUD mapping.

## 3. Configuration seam
- [ ] 3.1 `AppConfiguration`: resolve `baseURL` (+ optional `forceTransport`) from
  Info.plist/launch keys injected from `.env` at build; debug default; never a committed secret.
- [ ] 3.2 `AppDependencies.live` (real clients) vs `.demo`; **`.demo` is the default when
  unconfigured** so the app always launches and previews need no backend.

## 4. Authentication (depends on §0.1)
- [ ] 4.1 `AuthFeature`: Sign in with Apple + GitHub OAuth via `ASWebAuthenticationSession`
  (PKCE); exchange identity at `/auth/native/token` for the backend bearer.
- [ ] 4.2 Keychain token store (`AfterFirstUnlockThisDeviceOnly`); inject into
  `GraphQLClient.tokenProvider` and WS/SSE connect params; clear on sign-out.
- [ ] 4.3 401 handling: surface re-auth; refresh via `/auth/native/refresh` before expiry.

## 5. Validation
- [ ] 5.1 Kernel tests green; app target compiles on iOS + macOS (no simulator boot needed).
- [ ] 5.2 End-to-end against a live/staging Phoenix: sign in → search → live stream →
  library read, on at least one platform.
- [ ] 5.3 Demo path still launches and streams with no backend configured (regression).
- [ ] 5.4 `openspec validate wire-live-phoenix-runtime --strict`.
