# Tasks — bootstrap-swift-native

> Design + scaffold. No feature code until the proposal is approved. Tasks marked
> **[backend]** are cross-repo prerequisites tracked in the `Perplexica` repo.

## 0. Prerequisites (cross-repo, blocking)
- [ ] 0.1 **[backend]** Native token-auth endpoint: issue + refresh `Phoenix.Token`
  bearer tokens. `[satisfies native-security REQ: token issuance]`
- [ ] 0.2 **[backend]** Sign in with Apple verification (JWKS, iss/aud/exp, nonce).
- [ ] 0.3 **[backend]** Per-user rate limiting + LLM cost ceiling.
- [ ] 0.4 **[backend]** Confirm `close-production-gaps` launch gate (firewall, secret
  rotation, backups) is on track — public launch is blocked on it.

## 1. Repo & toolchain scaffold
- [ ] 1.1 SPM workspace: `PerplexicaKernel` package + `PerplexicaApp` multiplatform
  app target (iOS / iPadOS / macOS). Opens cleanly in Xcode.
- [ ] 1.2 Add TCA + (minimal) dependencies; pin versions.
- [ ] 1.3 CI: build all platforms, run kernel tests, `swift package audit`.

## 2. Kernel — domain & networking
- [ ] 2.1 Domain value types mirroring the GraphQL schema (Chat, Message, Block,
  Source, ModeConfig). Headless-testable.
- [ ] 2.2 `GraphQLClient` over URLSession (queries/mutations) with typed errors.
- [ ] 2.3 `RealtimeClient`: `URLSessionWebSocketTask` Absinthe subscription +
  SSE byte-stream fallback; emits the same event shapes as the web client.
- [ ] 2.4 Unit tests: event decoding, RFC-6902 patch application, transport fallback.

## 3. Kernel — cache & sync
- [ ] 3.1 SwiftData cache models (read-cache projection of Domain) + mappers.
- [ ] 3.2 `SyncEngine`: pull → upsert → render; reconnect delta reconciliation.
- [ ] 3.3 Offline read from cache; offline search queue with reconnect dispatch.
- [ ] 3.4 Last-write-wins on user-data edits keyed on server `updated_at`.
- [ ] 3.5 Tests: offline read, queue replay, conflict resolution, server-wins.

## 4. Features (TCA) + views
- [ ] 4.1 `AuthFeature`: Sign in with Apple + GitHub OAuth (ASWebAuthenticationSession,
  PKCE); token persisted to Keychain.
- [ ] 4.2 `SearchFeature`: start search, stream blocks, render incremental answer.
- [ ] 4.3 `LibraryFeature`: chats, bookmarks, archive/trash (mirrors web mutations).
- [ ] 4.4 Adaptive SwiftUI views: NavigationStack (iPhone) / NavigationSplitView
  (iPad/Mac); native-feel pass (safe areas, dynamic type, reduced-motion).

## 5. On-device AI
- [ ] 5.1 `OnDeviceAI` wrapper over Apple Foundation Models; capability-gated.
- [ ] 5.2 Wire title generation + query refinement + offline cached-content summary;
  degrade to server/no-op when unavailable.

## 6. Security hardening (client side)
- [ ] 6.1 Keychain token storage (`AfterFirstUnlockThisDeviceOnly`); no secrets in
  bundle/UserDefaults. `[satisfies native-security]`
- [ ] 6.2 ATS enforced, no Info.plist exceptions.
- [ ] 6.3 Verify token TTL/refresh handling; clear Keychain on sign-out.

## 7. Validation & launch readiness
- [ ] 7.1 End-to-end: sign in → search → stream → offline read → reconnect sync, on
  all three platforms.
- [ ] 7.2 Security review pass (token lifecycle, Apple JWT verification path,
  rate-limit behavior under load).
- [ ] 7.3 TestFlight build; confirm App Store auth requirements (Sign in with Apple
  present alongside GitHub).
