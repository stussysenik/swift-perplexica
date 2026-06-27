# Design — Native Apple Client + Cross-Platform Sync + Security

## Context

The web PWA, this native app, and any future client are **thin projections over
one Phoenix hub** on Hetzner. `pgvector` is the single source of truth. This is
the decision that ends the recurring "should we use Convex / SurrealDB / a second
backend" question: there is exactly one backend, and clients differ only in
presentation and local caching.

```
                       ┌─────────────────────────────────────────┐
                       │  Phoenix on Hetzner  (SINGLE TRUTH)       │
                       │  • GraphQL  — CRUD (chats, configs, marks) │
                       │  • Channels — realtime search streaming    │
                       │  • SSE      — firewall-tolerant fallback    │
                       │  • pgvector — answers, embeddings, history  │
                       └───────────────┬───────────────────────────┘
            ┌──────────────────────────┼──────────────────────────┐
       Web PWA (Redwood)        Native app (this repo)        thin web admin
       local cache + SW         SwiftData cache + TCA          (CRUD dashboard)
                       all reconcile against the same hub
```

## Goals / Non-Goals

**Goals**
- Native-feeling iOS / iPadOS / macOS client from one SwiftUI codebase.
- Offline **read** of cached chats/answers; offline search **queues** and runs on
  reconnect.
- Realtime streaming search identical in shape to the web client.
- A correct, *visibly intentional* security & crypto posture suitable for a public
  launch and engineering scrutiny.

**Non-Goals**
- No second source of truth (no CloudKit sync, no local-first replica engine).
- No CRDT — user data is single-author; last-write-wins is correct and simpler.
- No on-device RAG answer generation — retrieval needs the live web + the large
  server model.
- No backend rewrite. Phoenix stays.

## Architecture

### Module boundaries — the "common kernel"

```
PerplexicaApp (multiplatform app target)         ← thin SwiftUI views per platform
   └── depends on
PerplexicaKernel (Swift package, platform-agnostic)
   ├── Domain      — value types: Chat, Message, Block, Source, ModeConfig
   ├── Feature     — TCA reducers + state (SearchFeature, LibraryFeature, AuthFeature)
   ├── Networking  — GraphQLClient (URLSession), RealtimeClient (WS + SSE fallback)
   ├── Sync        — SyncEngine (reconcile, offline queue, cache projection)
   ├── Cache       — SwiftData models (read cache only) + mapping to Domain
   └── AI          — OnDeviceAI (Foundation Models wrapper, capability-gated)
```

`PerplexicaKernel` imports no UIKit/AppKit and is fully unit-testable headless.
Views are a pure projection of TCA state; all side effects are TCA `Effect`s.
This satisfies the "UI as a pure projection of state" architecture default.

### Platform adaptation

- **One app target**, `#if os(...)` only at the leaf-view level.
- iPhone → `NavigationStack`; iPad / Mac → `NavigationSplitView` (sidebar:
  library; content: chat; detail: sources).
- Respect safe-area insets, dynamic type, `prefers-reduced-motion`, dark/light.

### Networking & realtime (mirror the web transport strategy)

- **GraphQL over URLSession** for queries/mutations (`chats`, `messages`,
  `start_search`, `toggle_bookmark`, …) — reuse the existing schema verbatim.
- **Realtime**: `URLSessionWebSocketTask` speaking the Absinthe subscription
  protocol on the `search_updated` subscription. On WebSocket failure
  (proxy/firewall), fall back to the **SSE** endpoint `/api/sse/search/:id`
  exactly as the web client does — same PubSub topic, same event shapes
  (`block`, `update_block`, `research_complete`, `message_end`, `error`).
- Events apply as RFC-6902 patches to TCA state, identical semantics to web.

### Sync engine

- **Read**: GraphQL pull → map to Domain → upsert into SwiftData cache → TCA state
  renders from cache. Cache is a projection; server always wins on conflict.
- **Realtime**: live search events stream into the active session's state and are
  persisted to the cache as they finalize.
- **Offline read**: TCA reads from the SwiftData cache when the network is down.
- **Offline write (search)**: a composed-but-unsent search is enqueued
  (persisted) and dispatched on reconnect. User data edits (bookmark, archive,
  trash) are **last-write-wins** keyed on server `updated_at`; no merge logic.
- **Reconnect reconciliation**: on foreground/reconnect, pull deltas since the
  last server cursor, replay the offline queue, then resubscribe.

### On-device AI (progressive enhancement, capability-gated)

| Task | Where | Why |
|---|---|---|
| RAG search answer | **Server** (Phoenix → NIM) | needs live web retrieval + large model |
| Chat title generation | On-device Foundation Models | instant, offline, cheap |
| Query refinement / suggestions | On-device | instant, no round-trip |
| Summarize already-cached content offline | On-device | works with no network |

`OnDeviceAI` checks `SystemLanguageModel.availability` and **degrades to a server
call or a no-op** when Apple Intelligence is unavailable. Never a hard dependency.

## Security & Cryptography Model

Threat model: a **public** endpoint (Product Hunt) probed by strangers, and a
codebase **read by hiring engineers**. Both demand correct, standard,
non-home-grown crypto. Principle throughout: **use vetted primitives, never roll
our own.**

### 1. Transport
- TLS 1.3 everywhere (Traefik terminates today); HSTS with `includeSubDomains`
  (already set in the Phoenix router) → add `preload`.
- iOS **App Transport Security** enforced, **no exceptions** in `Info.plist`.
- Certificate pinning: **deferred** (brittle rotation; ATS + trusted CA suffices
  for v1) — documented decision, not an oversight.

### 2. Authentication — native token model
- Web keeps HMAC-signed session cookies. Native cannot use cookies cleanly, so
  Phoenix issues a **short-lived signed bearer token** via `Phoenix.Token`
  (HMAC-SHA256 over `secret_key_base`, built-in, with a TTL) on successful login.
  Refresh via a rotating longer-lived token; access token TTL ≤ 15 min.
- **Token storage**: iOS/macOS **Keychain**, accessibility
  `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`. Never `UserDefaults`,
  never the app bundle.
- **Sign in with Apple**: the returned identity token is a JWT signed by Apple.
  Phoenix MUST verify: signature against Apple's **JWKS** public keys, `iss =
  https://appleid.apple.com`, `aud =` our client_id, `exp` not past, and a
  **nonce** (client sends `SHA256(nonce)`; server compares) to defeat replay.
  Map Apple `sub` → user record.
- **GitHub OAuth**: `ASWebAuthenticationSession` with **PKCE**; reuse the existing
  Ueberauth flow but return a `Phoenix.Token` instead of setting a cookie.

### 3. Authorization & multi-tenancy
- Every query is scoped to the authenticated user server-side; the client never
  asserts identity. Per-user data isolation enforced in resolvers (not the client).
- Public-launch access decision is an open question (see proposal) with direct
  billing impact.

### 4. Secrets
- No secrets in git (verified — `git ls-files` is clean). Prod `secret_key_base`,
  NIM keys, OAuth secrets live only in Coolify env.
- Rotate any historically exposed secret (tracked in `close-production-gaps`
  REQ-SEC-005).

### 5. Data at rest
- pgvector on an encrypted Hetzner volume; backups **encrypted** and restore-tested
  (`close-production-gaps` Phase 2). Chats can contain sensitive queries → treat as
  PII: least-privilege DB access, encrypted backups.

### 6. Abuse / SSRF / input
- `scrape_url` is an SSRF vector — block private/link-local ranges *after* DNS
  resolution (rebinding defense), already scoped in `close-production-gaps`.
- Per-user **and** per-IP rate limiting (critical for public launch). Cost ceiling
  on the LLM path to cap a Product Hunt traffic spike.
- CSP header on the web; security headers (HSTS, X-Frame-Options, nosniff) already
  present in the router.

### 7. Supply chain
- `mix deps.audit`, `npm/yarn audit`, and Swift package pinning in CI before launch.

## Cross-repo dependencies (Perplexica backend)

These are **prerequisites**, specified and implemented in the `Perplexica` repo:
1. Native token-auth endpoint issuing/refreshing `Phoenix.Token` bearer tokens.
2. Sign in with Apple identity-token verification (JWKS + nonce).
3. Per-user rate limiting + LLM cost ceiling.
4. `close-production-gaps` (firewall, secret rotation, backups) — the launch gate.

## Risks / Trade-offs

- **Public LLM cost exposure** — biggest launch risk; mitigated by rate limits +
  cost ceiling + (optional) logged-out demo mode. Needs operator sign-off.
- **TCA learning curve** — chosen because it makes "UI = projection of state"
  literal and is highly testable; the cost is boilerplate, accepted for the
  showcase value.
- **One app target for three platforms** — adaptive-layout work up front; pays off
  as a single codebase and a stronger portfolio artifact.
