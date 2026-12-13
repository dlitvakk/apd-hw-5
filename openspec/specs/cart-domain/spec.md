# cart-domain Specification

## Purpose
Defines the shopping cart: which products it accepts, how quantities and line order evolve, and how the subtotal is computed in integer cents without silent overflow.

## Requirements

### Requirement: Cart starts empty
A new cart SHALL contain no lines and have a subtotal of 0 cents.

#### Scenario: Fresh cart
- **WHEN** a cart is created
- **THEN** it has no lines and its subtotal is 0

### Requirement: Adding appends lines in first-addition order
Adding a valid product not yet in the cart SHALL append a new line with quantity 1 at the end.

#### Scenario: Two different products
- **WHEN** products A then B are added
- **THEN** the lines are A (quantity 1) then B (quantity 1)

### Requirement: Adding an identical product increments quantity
Adding a product equal in ID, name and price to an existing line SHALL increment that line's quantity by 1 and keep its position.

#### Scenario: Repeat add keeps position
- **WHEN** A, B, then A are added
- **THEN** the lines are A (quantity 2) then B (quantity 1)

### Requirement: Removing decrements quantity
Removing by ID SHALL decrement the matching line's quantity by 1 and remove the line when the quantity reaches zero.

#### Scenario: Decrement
- **WHEN** a line with quantity 2 is removed once
- **THEN** the line remains with quantity 1

#### Scenario: Remove last unit
- **WHEN** a line with quantity 1 is removed
- **THEN** the line no longer exists

#### Scenario: Re-adding goes to the end
- **WHEN** A and B are added, A is removed completely, then A is added again
- **THEN** the lines are B then A

### Requirement: Removing an unknown ID fails
Removing an ID that is not in the cart SHALL throw `CartError.unknownProduct` and leave the cart unchanged.

#### Scenario: Unknown ID
- **WHEN** an ID not in the cart is removed
- **THEN** `unknownProduct` is thrown and the lines are identical to before

### Requirement: Subtotal sums quantity times price
The subtotal SHALL equal the sum over all lines of quantity multiplied by price, in integer cents.

#### Scenario: Mixed quantities
- **WHEN** the cart holds A (price 125, quantity 2) and B (price 340, quantity 1)
- **THEN** the subtotal is 590

#### Scenario: Zero price
- **WHEN** the cart holds only a product priced 0
- **THEN** the subtotal is 0

### Requirement: Invalid products are rejected
A product SHALL be invalid, and adding it SHALL throw `CartError.invalidProduct`, if its ID is empty, its name is empty, its price is negative, or its ID already belongs to a non-identical product in the cart. Whitespace-only names and zero prices SHALL be valid.

#### Scenario: Empty ID
- **WHEN** a product with an empty ID is added
- **THEN** `invalidProduct` is thrown

#### Scenario: Empty name
- **WHEN** a product with an empty name is added
- **THEN** `invalidProduct` is thrown

#### Scenario: Negative price
- **WHEN** a product with a negative price is added
- **THEN** `invalidProduct` is thrown

#### Scenario: ID conflict
- **WHEN** a product is added whose ID matches a cart line but whose name or price differs
- **THEN** `invalidProduct` is thrown

#### Scenario: Allowed edge values
- **WHEN** a product with name "   " and price 0 is added
- **THEN** it is accepted as a new line

### Requirement: Failed operations leave the cart unchanged
Any `add`, `remove` or subtotal call that throws SHALL NOT alter the lines, their order or their quantities.

#### Scenario: Rejected add
- **WHEN** an invalid product is added to a non-empty cart
- **THEN** the lines are identical to before

### Requirement: Arithmetic overflow is reported
`subtotalCents()` SHALL throw `CartError.overflow` if any line total or the running sum exceeds `Int` range. `add` SHALL throw `CartError.overflow` without changing the cart if incrementing a quantity would exceed `Int` range.

#### Scenario: Line total overflow
- **WHEN** a product priced `Int.max` has quantity 2
- **THEN** `subtotalCents()` throws `overflow`

#### Scenario: Sum overflow
- **WHEN** two lines each total `Int.max` / 2 + 1
- **THEN** `subtotalCents()` throws `overflow`

#### Scenario: Quantity overflow
- **WHEN** a line already has quantity `Int.max` and the same product is added
- **THEN** `overflow` is thrown and the quantity stays `Int.max`
