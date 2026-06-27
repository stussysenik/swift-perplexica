# ADR 0001 — Native unidirectional `Store` instead of a TCA dependency

- **Status:** Accepted
- **Date:** 2026-06-26
- **Context:** apply stage of `bootstrap-swift-native`

## Context

`design.md` names **The Composable Architecture (TCA)** as the architecture, to
make "UI = pure projection of state" literal and testable. Two forces pushed back
during implementation:

1. The SwiftUI guidance for this project prefers native state (`@Observable`) and
   says not to add third-party frameworks without cause.
2. The brief reframed the deliverable as a **staff iOS UI/frontend portfolio** —
   the signal that matters is UI craft and architecture *understanding*, not
   adoption of a specific library. A heavy macro dependency adds build friction
   and reviewer noise without showcasing that craft.

## Decision

Implement the same unidirectional pattern natively in `Feature`:

- `Store<State, Action>` — `@MainActor @Observable`, exposes read-only `state` and
  `send(_:)`. Views never mutate state.
- `Effect<Action>` — a value describing side-effect work (`run` / `cancel` /
  `none`), with `String` ids for cancellable long-running work (the search stream).
- `Send<Action>` — the callback effects use to feed actions back, no-op after
  cancellation.

Reducers are plain `(inout State, Action) -> Effect<Action>` functions, identical
in shape to a TCA reducer.

## Consequences

- **+** Zero third-party dependencies; faster cold builds; nothing to audit in the
  supply chain before launch.
- **+** Demonstrates the pattern is understood deeply enough to express from first
  principles — and keeps `Store` ~80 lines, readable end to end.
- **+** Pure, synchronous reducers are trivially unit-testable (see
  `SearchFeatureTests`) without a TestStore.
- **−** No TCA ecosystem niceties (composable reducer operators, navigation tools,
  exhaustive `TestStore` diffing). Acceptable at this surface area.
- **Migration path:** because the reducer signature mirrors TCA's, moving to TCA
  later is mechanical — wrap each `reduce(into:action:)` in a `Reducer` and map
  `Effect` cases. The decision is reversible.
