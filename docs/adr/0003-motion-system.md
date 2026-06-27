# ADR 0003 — Motion as design tokens; GPU-bound, interruptible, accessible

- **Status:** Accepted
- **Date:** 2026-06-26

## Context

The brief calls for fast, GPU-bound rendering and "production GSAP-like" motion in
SwiftUI. Motion is easy to do badly — ad-hoc `.animation` calls, main-thread
layout animations, and effects that ignore Reduce Motion. It needs the same
rigor as the rest of the design system.

## Decision

Treat motion as a **token group** (`Motion`) and standardize on GPU-friendly,
interruptible techniques.

- **Springs over durations.** All semantic animations are springs
  (`microFeedback`, `transition`, `emphasis`, `gentle`). Springs are physical and
  interruptible — a tap mid-animation retargets smoothly, the SwiftUI analogue of
  GSAP's overwrite behavior. Durations/bounce follow the loaded motion-audit
  principles: fast + near-zero bounce for high-frequency UI, bounce reserved for
  genuine emphasis.
- **Transform-only animation.** Components animate `opacity`, `scaleEffect`,
  `offset`, and `blur` — all evaluated on the render server (GPU-composited, off
  the main thread). No animating of layout-driving properties in hot paths.
- **Right tool per effect:**
  - `PhaseAnimator` for self-contained loops (`TypingDots`) — no timer state.
  - `TimelineView(.animation)` for clock-driven rendering (`ShimmerHighlight`,
    animated `MeshGradient` in `AuroraBackground`).
  - `scrollTransition` for scroll-driven reveals (`ScrollReveal`) — evaluated
    against live scroll position on the render server, interruptible by flings.
  - Per-element staggered enter recipe (opacity + offset + de-blur) for
    `StreamingText`'s word-by-word answer reveal.
- **Reduce Motion is mandatory.** Every motion component checks
  `accessibilityReduceMotion` and degrades to a quick cross-fade or a static
  render — motion is never simply removed, and never forced.

## Consequences

- **+** Motion is consistent, centrally tunable, and cheap to apply correctly.
- **+** Effects stay smooth under load because the heavy ones are render-server /
  GPU work, not main-thread `withAnimation` loops.
- **+** Accessibility is built in, not bolted on.
- **−** `TimelineView`-driven effects redraw every frame while visible; they are
  used only where continuous motion is the point (shimmer, aurora) and are gated
  by Reduce Motion. Runtime FPS should still be confirmed in Instruments on-device
  (out of scope for this code-only pass).
