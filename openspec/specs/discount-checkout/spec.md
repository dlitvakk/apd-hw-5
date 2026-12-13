# discount-checkout Specification

## Purpose
Defines how a checkout total is derived from a cart and an injected discount strategy, so pricing rules can vary without changing the cart.

## Requirements

### Requirement: Total is subtotal minus discount
`checkoutTotal(cart:strategy:)` SHALL return the cart subtotal in cents minus the discount returned by the strategy.

#### Scenario: Fixed discount
- **WHEN** the subtotal is 590 and the strategy returns 90
- **THEN** the total is 500

#### Scenario: Empty cart
- **WHEN** the cart is empty and the strategy returns 0
- **THEN** the total is 0

### Requirement: Strategy is asked once with the subtotal
The function SHALL call the strategy exactly once per invocation and pass the cart's subtotal in cents.

#### Scenario: Spy strategy
- **WHEN** a spy strategy is injected for a cart with subtotal 590
- **THEN** it is called once, with 590

### Requirement: Boundary discounts are valid
A discount of 0 and a discount equal to the subtotal SHALL be accepted.

#### Scenario: No discount
- **WHEN** the strategy returns 0
- **THEN** the total equals the subtotal

#### Scenario: Full discount
- **WHEN** the strategy returns the subtotal
- **THEN** the total is 0

### Requirement: Invalid discounts are rejected
If the discount is negative or greater than the subtotal, the function SHALL throw `CheckoutError.invalidDiscount`.

#### Scenario: Negative discount
- **WHEN** the strategy returns -1
- **THEN** `invalidDiscount` is thrown

#### Scenario: Discount above subtotal
- **WHEN** the strategy returns the subtotal plus 1
- **THEN** `invalidDiscount` is thrown

#### Scenario: Any positive discount on an empty cart
- **WHEN** the cart is empty and the strategy returns 1
- **THEN** `invalidDiscount` is thrown

### Requirement: Cart overflow propagates
If the subtotal overflows, the function SHALL throw `CartError.overflow` and SHALL NOT call the strategy.

#### Scenario: Overflowing cart
- **WHEN** the cart subtotal overflows
- **THEN** `overflow` is thrown and the strategy was not called

### Requirement: Checkout does not modify the cart
The function SHALL NOT change the cart passed to it.

#### Scenario: Cart unchanged
- **WHEN** checkout succeeds or throws
- **THEN** the cart lines are identical to before
