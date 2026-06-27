# swift-perplexica

Native Apple client (iOS · iPadOS · macOS) for [Perplexica](../Perplexica) — an
AI-powered, source-traceable search engine.

> **One backend, thin clients.** This app is a projection over the existing
> Phoenix backend (Elixir, on Hetzner), which is the single source of truth.
> There is no second database, no CloudKit, no Convex. The web PWA and this
> native app consume the same GraphQL + Channels API.

## Status

**Apply stage — client foundation implemented and building.** Runs as an offline
demo on in-memory mock clients (no backend required). Verified building for
iOS 26 and macOS 26; kernel unit tests pass.

```bash
# Kernel (headless): build + test the platform-agnostic package
cd PerplexicaKernel && swift test

# App: generate the Xcode project and build (the .xcodeproj is generated, not committed)
xcodegen generate
open PerplexicaApp.xcodeproj        # ⌘R to run; or build from CLI:
xcodebuild build -scheme PerplexicaApp -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO
```

### What's implemented in this pass

- **`Domain`** — `Sendable` value types (`Chat`/`Message`/`Block`/`Source`/`ModeConfig`)
  with phantom-typed ids; Codable; unit-tested.
- **`DesignSystem`** — two-tier design tokens (primitives → semantic roles) behind
  a `Theme` environment; a documented component library (`DSButton`, `Chip`,
  `SurfaceCard`, `FlowLayout`, `ComponentGallery`) and a GPU-bound motion system
  (`StreamingText`, `Skeleton`/shimmer, `TypingDots`, animated `AuroraBackground`,
  `scrollReveal`). All Reduce-Motion aware. See [ADR 0002](docs/adr/0002-design-tokens-and-theme.md),
  [ADR 0003](docs/adr/0003-motion-system.md).
- **`Networking`** — transport contracts (`SearchClient`/`LibraryClient`), the
  typed `SearchEvent` stream mirroring the web wire events, a `GraphQLClient` over
  URLSession with a typed error surface, and mock clients for the demo.
- **`Feature`** — a native unidirectional `Store`/`Effect`/`Send` (no third-party
  framework; see [ADR 0001](docs/adr/0001-native-unidirectional-store.md)) with
  `SearchFeature` (streaming) and `LibraryFeature`; unit-tested.
- **`PerplexicaApp`** — adaptive shell (`NavigationStack` on iPhone,
  `NavigationSplitView` on iPad/Mac), Search + Library + Design System screens.

### Not yet implemented (documented seams)

Live GraphQL/WebSocket/SSE clients, the SwiftData read-cache + `SyncEngine`,
on-device AI (Foundation Models), and the auth/Keychain flow. Each has a protocol
seam in place so it drops in without touching the feature or view layers.

The full system design, security model, and task breakdown live in the OpenSpec
change:

- `openspec/changes/bootstrap-swift-native/proposal.md` — why + scope
- `openspec/changes/bootstrap-swift-native/design.md` — **architecture, sync,
  on-device AI, and the security & cryptography model**
- `openspec/changes/bootstrap-swift-native/tasks.md` — ordered work items
- `openspec/changes/bootstrap-swift-native/specs/` — capability specs

## Planned structure

```
PerplexicaApp/        multiplatform SwiftUI app target (thin views per platform)
PerplexicaKernel/     Swift package — the "common kernel":
  Domain/             value types mirroring the GraphQL schema
  Feature/            TCA reducers + state (UI is a pure projection of this)
  Networking/         GraphQL (URLSession) + Realtime (WebSocket + SSE fallback)
  Sync/               SyncEngine — cache projection, offline queue, reconcile
  Cache/              SwiftData read-cache (NOT a source of truth)
  AI/                 OnDeviceAI — Apple Foundation Models, capability-gated
```

## Principles

- **Single source of truth** = the Phoenix hub. The local SwiftData store is a
  read cache; the server always wins on conflict.
- **UI = projection of TCA state.** Side effects live in TCA `Effect`s.
- **Use vetted crypto, never roll our own** — `Phoenix.Token` bearer auth,
  Keychain storage, Apple JWKS verification, enforced ATS.
- Follow the global Swift agent skills before writing Swift.

## Backend dependencies

Native token auth, Sign in with Apple verification, and per-user rate limits are
backend changes tracked in the `Perplexica` repo — prerequisites for this client
and for the public launch.
