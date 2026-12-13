# Proposal

## Why

The bonus (4 points) asks for `checkoutTotal(cart:strategy:)`, which is a stub returning 0. The `DiscountStrategy` protocol and `CheckoutError.invalidDiscount` already exist in the starter, so only the behavior is missing.

## What Changes

- `checkoutTotal(cart:strategy:)` computes the cart subtotal, asks the injected strategy for the discount exactly once with that subtotal, validates it, and returns subtotal minus discount.
- A discount that is negative or greater than the subtotal throws `CheckoutError.invalidDiscount`.
- Cart overflow from the subtotal propagates as `CartError.overflow`.
- Add our own tests with spy and fixed strategies.

Rubric target: Bonus, 4 points. Out of scope: any concrete discount type (none is prescribed), changes to `DiscountStrategy` or error signatures, UI for discounts.

## Capabilities

### New Capabilities
- `discount-checkout`: computing a checkout total from a cart and an injected discount strategy.

### Modified Capabilities

## Impact

- `Sources/CartDomain/Cart.swift` (body of `checkoutTotal` only).
- New file `Tests/ArchitectureTests/CheckoutTests.swift`.
