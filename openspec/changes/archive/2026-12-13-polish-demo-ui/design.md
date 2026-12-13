# Design

## Context

The shell redraws via a `revision` counter because `Shop` is not observable, and uses `@State`. It runs as a bare SwiftPM executable on macOS 13+. See proposal.md.

## Goals / Non-Goals

**Goals:**
- Native-looking macOS layout using only SwiftUI available in macOS 13 (no `#Preview` macros, no macOS 14 APIs).
- Keep the `revision` redraw mechanism; do not change `Shop` to be observable.

**Non-Goals:**
- Animations that depend on observation, localization, accessibility audits beyond sensible labels.

## Decisions

- **Money formatting** with a small private helper: `String(format: "$%d.%02d", cents / 100, cents % 100)`, guarded for negatives, since the subtotal can only be non-negative.
- **Errors:** catch in button actions and store a message in `@State`, cleared on the next successful action.
- **Load on launch:** `.onAppear { shop.reload(); revision += 1 }` once.
- **Design direction:** the frontend-design skill guides typography, spacing and color within SwiftUI system styles (materials, `.rounded` design fonts, semantic colors) so light and dark mode both work.

## Risks / Trade-offs

- [Visual quality cannot be verified by tests] → verify by building, launching, and checking a screenshot if available.
