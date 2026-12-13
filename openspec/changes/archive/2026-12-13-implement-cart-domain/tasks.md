# Tasks

## 1. Add, remove and ordering

- [x] 1.1 Create `Tests/ArchitectureTests/CartTests.swift` with tests for the empty cart, append order, increment keeping position, decrement, line removal, re-add going to the end and unknown removal leaving the cart unchanged; verify they fail against the stub (`swift test --filter CartTests`)
- [x] 1.2 Implement `Cart.add` (append / increment) and `Cart.remove` in `Sources/CartDomain/Cart.swift`; verify the 1.1 tests and the starter `testAddingSameProductIncrementsQuantity` pass

## 2. Subtotal

- [x] 2.1 Add subtotal tests (mixed quantities, zero price, empty cart) and implement `subtotalCents()`; verify with `swift test --filter CartTests`

## 3. Validation and overflow

- [x] 3.1 Add tests for empty ID, empty name, negative price, ID conflict by name and by price, whitespace name and zero price allowed, each asserting the lines are unchanged after a throw; implement validation in `add`; verify tests pass
- [x] 3.2 Add an internal `init(lines:)` on `Cart`, then add tests (via `@testable import CartDomain`) for line-total overflow, sum overflow and quantity-increment overflow with unchanged state; implement overflow checks; verify tests pass

## 4. Integration

- [x] 4.1 Run the full `swift test` and confirm all CartTests pass (the starter `Shop` test may still fail until the presentation change); run `swift package dump-package` and confirm the module table is unchanged

## Workflow follow-up

- Run `openspec validate implement-cart-domain --strict`.
- Archive the change after review.
