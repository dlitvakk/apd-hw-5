# Tasks

## 1. Checkout total

- [x] 1.1 Create `Tests/ArchitectureTests/CheckoutTests.swift` covering subtotal minus discount, a spy called once with the subtotal, discounts of 0 and equal to the subtotal, negative and too-large discounts, an empty cart with discount 0 and 1, overflow propagation without calling the strategy, and the cart staying unchanged; verify they fail against the stub with `swift test --filter CheckoutTests`
- [x] 1.2 Implement `checkoutTotal(cart:strategy:)` in `Sources/CartDomain/Cart.swift`; verify all CheckoutTests pass

## 2. Integration

- [x] 2.1 Run the full `swift test` and confirm every test passes; run `swift package dump-package` and confirm the module table is unchanged

## Workflow follow-up

- Run `openspec validate add-discount-checkout --strict`.
- Archive the change after review.
