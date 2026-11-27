# swift-perplexica

Source-traceable search reaches iPhone, iPad and Mac from one Phoenix backend.

**Reviewed 2026-11-27** · 2026-06-27 → 2026-08-20 · 3 commits

- **What it is** — Native Apple client over the Perplexica GraphQL and Channels API.
- **Focus** — Streaming search and a saved library without a second database.
- **Learning outcome** — Run an offline demo with mock clients and inspect the component gallery across adaptive shells.
- **Innovation** — A hand-written unidirectional `Store`/`Effect`/`Send` replaces a third-party framework, keeping side effects behind one typed seam.
- **Build** — 54-day build, 3 commits

## Screenshots / evidence

No captured visual surface — no simulator capture is committed for this foundation stage.

## Run

```sh
cd PerplexicaKernel && swift test
xcodegen generate
open PerplexicaApp.xcodeproj
xcodebuild build -scheme PerplexicaApp -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO
```

## Details

- SwiftData is a read cache; the Phoenix hub always wins on conflict.
- Design tokens run primitives → semantic roles behind a `Theme` environment; motion respects Reduce Motion.
- Live GraphQL/WebSocket clients, sync and Keychain auth sit behind documented protocol seams.
