# ADR 0002 — Two-tier design tokens behind a `Theme` environment

- **Status:** Accepted
- **Date:** 2026-06-26

## Context

The client needs a coherent, maintainable visual language across three platforms,
and the design system is the portfolio's centerpiece. The question is how design
decisions (color, type, spacing, motion) are expressed so they stay consistent and
re-skinnable as the app grows.

## Decision

A **two-tier token architecture**, injected through the SwiftUI environment:

- **Tier 1 — primitives** (`Palette`): raw color ramps. The only place hex lives.
- **Tier 2 — semantics** (`ColorTokens`, `Typography`, `Spacing`, `Radius`,
  `Elevation`, `Motion`): named by *role*, never by value. Components consume these.
- `Theme` aggregates all token groups and is read via `@Environment(\.theme)`
  (declared with the `@Entry` macro). Defaults to `.perplexica`.

Color tokens resolve light/dark automatically via a single `Color.adaptive(light:dark:)`
bridge, so a token stays one value yet adapts to the color scheme without an asset
catalog.

## Consequences

- **+** Re-skinning (high-contrast theme, a partner brand) is one `Theme` value
  swap — the scalability property a token system exists to provide.
- **+** Components can't drift: there are no magic numbers or ad-hoc colors at call
  sites; everything pulls from a named role.
- **+** Typography maps to Dynamic Type text styles, so accessibility sizing works
  everywhere for free.
- **−** A small `UIKit`/`AppKit` bridge is required for adaptive colors. It is
  isolated to one file and used only to build `Color`s — no UIKit UI.
- **−** Indirection: reading a color is `theme.colors.accent`, not `.blue`. The
  consistency payoff is worth the extra hop.
