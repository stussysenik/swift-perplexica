# bootstrap-swift-native

## Why

Perplexica ships a web PWA today. To reach native parity on Apple platforms —
and to serve as a public Product Hunt launch and an engineering-hiring showcase
— we need a native iOS / iPadOS / macOS client that feels native (not a webview),
works offline for reading, and syncs through the existing Phoenix backend so the
web and native experiences share one source of truth.

This change is the **design and bootstrap** of that client: architecture,
module boundaries, sync protocol, on-device-AI strategy, and the security /
cryptography model. No application code is written at the proposal stage; the
Xcode/SPM scaffold and feature work land in the apply stage after approval.

## What Changes

- **NEW** a multiplatform SwiftUI app (`PerplexicaApp`) targeting iOS, iPadOS,
  and macOS from one codebase, with adaptive navigation (NavigationStack on
  iPhone, NavigationSplitView on iPad/Mac).
- **NEW** `PerplexicaKernel` Swift package — platform-agnostic TCA reducers,
  domain models, the GraphQL/WebSocket/SSE networking client, the sync engine,
  and the SwiftData cache schema. The "common kernel" shared across all targets.
- **NEW** cross-platform sync against the Phoenix hub: GraphQL reads/writes,
  Channels (WebSocket) realtime streaming, SSE fallback, offline read cache +
  reconnect reconciliation, and an offline search queue (last-write-wins; no CRDT,
  because user data is single-author).
- **NEW** on-device AI via Apple Foundation Models for offline/lightweight tasks
  (chat titles, query refinement, summarizing cached content), gated on device
  capability; the primary RAG answer stays server-side.
- **NEW** native security & cryptography model: Keychain token storage, ATS,
  Sign in with Apple identity-token verification (JWKS, nonce), GitHub OAuth via
  `ASWebAuthenticationSession` (PKCE), short-lived signed bearer tokens.
- **BACKEND (cross-repo, tracked separately):** native token-auth endpoint,
  Sign in with Apple verification, and per-user rate limits are required of the
  Phoenix backend. They are noted here as dependencies and specified in the
  `Perplexica` repo, not implemented in this one.

## Impact

- **New repo**, no migration risk to the running web app or backend data.
- **Affected specs (this repo):** `native-client`, `cross-platform-sync`,
  `native-security`, `on-device-ai`.
- **Cross-repo dependency:** backend auth + rate-limit changes in `Perplexica`
  must land before native auth and public launch.
- **Launch gate:** the public Product Hunt launch is blocked on the `Perplexica`
  `close-production-gaps` change (firewall, secret rotation, backups — currently
  6/25) regardless of native progress.

## Open Questions

- **Public access vs invite-only at launch.** A public Product Hunt launch sends
  unauthenticated strangers at an LLM-backed (NIM) pipeline — a real cost and
  abuse surface. Recommendation: open sign-up (Sign in with Apple / GitHub) with
  strict per-user data isolation, per-user + per-IP rate limits, and a cost ceiling;
  consider a cached/demo mode for logged-out visitors. Needs operator sign-off
  before launch because it has a direct billing impact.
- **Certificate pinning** on native: deferred. Brittle to rotate; ATS + a trusted
  CA is sufficient for v1. Revisit if threat model demands it.
