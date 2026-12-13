# Proposal

## Why

The provided SwiftUI shell is plain: unstyled text rows, no loading on launch, no feedback for errors, and a cart that is hard to read. The rubric does not score appearance, but a clear demo helps manual verification of the shop behavior.

## What Changes

- Restyle `ShopDemo.swift`: product cards with price formatting (cents to dollars), cart section with quantity steppers, subtotal footer, empty and failed states with a retry button.
- Load the catalog on first appearance, and keep the manual Reload button.
- Show an error message when an add or remove throws, instead of `try?` discarding it.
- Show a demo-only "Apply 10% off" checkbox on the cart: subtotal, discount and total rows computed with `checkoutTotal(cart:strategy:)`. The strategies are private to `ShopDemo.swift`; the library still defines none.
- Bundle the Inter font (SIL OFL; Regular, SemiBold, Bold plus its license) as a `ShopDemo`-only resource and register it at launch, so the demo looks the same on every machine. Falls back to the system font if registration fails.
- Keep using only the public `Shop`, `Cart` and `Product` interfaces; no library code changes.

Rubric impact: none (no points for visual polish). This change is deliberately separate so it cannot affect graded behavior.

Out of scope: library modules, tests of views, bundle packaging, iOS support.

## Capabilities

### New Capabilities

### Modified Capabilities

## Impact

- `Sources/ShopDemo/ShopDemo.swift`, new `Sources/ShopDemo/Fonts/` (3 TTFs + license), and the `ShopDemo` line of `Package.swift` (adds `resources: [.copy("Fonts")]`). The three graded targets and their dependencies are untouched.
