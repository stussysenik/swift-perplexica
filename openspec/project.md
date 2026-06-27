# swift-perplexica

## Overview

Native Apple client (iOS, iPadOS, macOS) for Perplexica — an AI-powered,
source-traceable search engine. This repository holds **only** the Swift client
and its design; the backend lives in the separate `Perplexica` repo (Elixir /
Phoenix on Hetzner) and remains the **single source of truth**. Every client —
the web PWA and this native app — is a thin projection over the same Phoenix
hub: GraphQL for CRUD, Phoenix Channels (WebSocket) for realtime search
streaming, SSE as the firewall-tolerant fallback.

## Why a separate repo

- Independent toolchain (Xcode / Swift Package Manager) and release cadence
  (App Store) from the web monorepo.
- A clean API contract (the Phoenix GraphQL schema) is the only coupling —
  no shared build, no shared deploy.

## Stack

- **Language / UI**: Swift 6, SwiftUI (multiplatform single app target).
- **Architecture**: The Composable Architecture (TCA) — reducers and domain
  logic live in a platform-agnostic **`PerplexicaKernel`** Swift package; views
  are thin per-platform projections of TCA state.
- **Local store**: SwiftData as an **offline read cache only** — a projection of
  server state, never a second source of truth. No CloudKit (would split truth).
- **Networking**: URLSession — a minimal GraphQL client + `URLSessionWebSocketTask`
  for Absinthe subscriptions, with an SSE byte-stream fallback that mirrors the
  web client's transport-degradation strategy.
- **On-device AI**: Apple Foundation Models (Apple Intelligence) for lightweight,
  offline-capable tasks only (titles, query refinement, summarizing already-cached
  content). The retrieval-augmented *answer* is always server-side.
- **Auth**: Sign in with Apple **and** GitHub OAuth (via `ASWebAuthenticationSession`),
  both exchanged for a short-lived signed bearer token issued by Phoenix.

## Conventions

- Follow the global Swift agent skills (SwiftUI Pro, Swift Concurrency Pro,
  Swift Testing Pro, SwiftData Pro, Swift Architecture) referenced in the user's
  CLAUDE.md before writing Swift.
- UI is a pure projection of TCA state. Side effects live in TCA `Effect`s, never
  in views.
- Keep diffs minimal; match local style; no drive-by refactors.

## Relationship to the backend

The Phoenix GraphQL schema (`PerplexicaWeb.Schema`) is the contract. Backend
changes required by this client (native token auth, Sign in with Apple identity
verification, multi-client rate limits) are tracked as OpenSpec changes in the
`Perplexica` repo, not here.
