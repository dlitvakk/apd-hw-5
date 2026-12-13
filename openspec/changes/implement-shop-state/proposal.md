# Proposal

## Why

The rubric's "Presentation state" category (3 points) is stubbed: `Shop.init` ignores its source, `reload()` does nothing and `add`/`remove` never touch the cart. The starter test `testInjectedCatalogPopulatesShop` fails, and the demo UI cannot show products.

## What Changes

- `Shop(source:)` retains the injected `CatalogSource`; initial state is `.idle` with an empty cart.
- `reload()` sets `.loading`, calls the source exactly once, then sets `.loaded(products)` (including empty) or `.failed`. It never modifies the cart.
- `add(id:)` finds the first product with that ID in the current `.loaded` list and adds it to the cart; otherwise throws `CartError.unknownProduct` (also from `.idle`, `.loading` and `.failed`).
- `remove(id:)` delegates to the cart regardless of catalog state.
- Add our own tests in a new test file.

Rubric target: Presentation state, 3 points (2 for load, injected source and cart updates; 1 for `.loading` observable inside the source, failure to `.failed`, and add from a failed state).

Out of scope: `Cart` and catalog internals (done), the SwiftUI shell (unscored, unchanged), checkout and discounts, async or threaded loading.

## Capabilities

### New Capabilities
- `shop-presentation-state`: catalog loading state and cart mutation through the shop.

### Modified Capabilities

## Impact

- `Sources/ShoppingApp/Shop.swift` (bodies and one stored property).
- New file `Tests/ArchitectureTests/ShopTests.swift`.
- No manifest or public API changes.
