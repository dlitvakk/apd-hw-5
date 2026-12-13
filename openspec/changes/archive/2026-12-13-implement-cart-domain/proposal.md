# Proposal

## Why

The rubric's "Cart domain" category (3 points) is entirely stubbed: `Cart.add`, `Cart.remove` and `Cart.subtotalCents` do nothing, so the starter test fails. All later layers (`Shop`, checkout) build on a correct cart.

## What Changes

- Implement `Cart.add(_:)`: append a quantity-1 line in first-addition order, increment on an identical product, validate input, detect quantity overflow.
- Implement `Cart.remove(id:)`: decrement, drop the line at zero, throw `.unknownProduct` for an unknown ID.
- Implement `Cart.subtotalCents()` with overflow detection.
- Every failing call leaves the cart unchanged.
- Add our own tests in a new test file (the staff replace `PublicTests.swift`).

Rubric target: Cart domain, 3 points (2 for add/remove/order/quantity/subtotal, 1 for validation, unchanged state and overflow).

Out of scope: `checkoutTotal` and `DiscountStrategy` (bonus change), catalog loading, `Shop`, any change to public signatures. `Product` is already immutable, equatable and Codable and stays as is.

## Capabilities

### New Capabilities
- `cart-domain`: cart contents, quantities, ordering, product validation, subtotal and overflow behavior.

### Modified Capabilities

## Impact

- `Sources/CartDomain/Cart.swift` (bodies of three methods; possibly one internal initializer for tests).
- New file `Tests/ArchitectureTests/CartTests.swift`.
- No manifest or public API changes.
