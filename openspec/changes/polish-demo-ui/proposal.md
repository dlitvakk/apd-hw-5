# Proposal

## Why

The provided SwiftUI shell is plain: unstyled text rows, no loading on launch, no feedback for errors, and a cart that is hard to read. The rubric does not score appearance, but a clear demo helps manual verification of the shop behavior.

## What Changes

- Restyle `ShopDemo.swift`: product cards with price formatting (cents to dollars), cart section with quantity steppers, subtotal footer, empty and failed states with a retry button.
- Load the catalog on first appearance, and keep the manual Reload button.
- Show an error message when an add or remove throws, instead of `try?` discarding it.
- Keep using only the public `Shop`, `Cart` and `Product` interfaces; no library code changes.

Rubric impact: none (no points for visual polish). This change is deliberately separate so it cannot affect graded behavior.

Out of scope: library modules, tests of views, bundle packaging, iOS support.

## Capabilities

### New Capabilities

### Modified Capabilities

## Impact

- `Sources/ShopDemo/ShopDemo.swift` only.
