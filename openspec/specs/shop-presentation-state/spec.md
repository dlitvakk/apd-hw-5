# shop-presentation-state Specification

## Purpose
Defines the observable state a presentation layer binds to: the catalog loading state and the cart, and how loading, adding and removing change them.

## Requirements

### Requirement: Initial state
A newly created shop SHALL have catalog state `.idle` and an empty cart, and SHALL NOT call its source until `reload()`.

#### Scenario: Fresh shop
- **WHEN** a shop is created with a source
- **THEN** the state is `.idle`, the cart has no lines, and the source has not been called

### Requirement: Reload loads the catalog from the injected source
`reload()` SHALL call the injected source exactly once and, on success, set the state to `.loaded` with the products in source order, including an empty list.

#### Scenario: Successful reload
- **WHEN** the source returns products A then B and `reload()` is called
- **THEN** the state is `.loaded([A, B])` and the source was called once

#### Scenario: Empty catalog
- **WHEN** the source returns an empty list
- **THEN** the state is `.loaded([])`

#### Scenario: Repeated reload
- **WHEN** `reload()` is called twice
- **THEN** the source was called twice and the state reflects the second result

### Requirement: Loading is observable during the source call
`reload()` SHALL set the state to `.loading` before invoking the source, so code running inside the source sees `.loading`.

#### Scenario: State seen from inside the source
- **WHEN** the source reads the shop's state while `reload()` is executing
- **THEN** it reads `.loading`

#### Scenario: Reload from a loaded state
- **WHEN** the shop is `.loaded` and `reload()` is called
- **THEN** the source sees `.loading`, not the previous products

### Requirement: Source failure sets failed state
If the source throws, `reload()` SHALL set the state to `.failed` and SHALL NOT propagate the error.

#### Scenario: Failing source
- **WHEN** the source throws and `reload()` is called
- **THEN** the state is `.failed`

#### Scenario: Recovery
- **WHEN** a failed shop is reloaded and the source now succeeds
- **THEN** the state is `.loaded` with the products

### Requirement: Reload never changes the cart
`reload()` SHALL leave the cart's lines and quantities unchanged, whether it succeeds or fails.

#### Scenario: Cart survives reload
- **WHEN** the cart holds items and `reload()` succeeds or fails
- **THEN** the cart lines are identical to before

### Requirement: Add looks up the loaded catalog
`add(id:)` SHALL add to the cart the first product in the current `.loaded` list whose ID matches, and SHALL throw `CartError.unknownProduct` if there is no such product or the state is not `.loaded`.

#### Scenario: Add a loaded product
- **WHEN** the state is `.loaded([A, B])` and `add(id: "b")` is called twice
- **THEN** the cart holds B with quantity 2

#### Scenario: Duplicate IDs in the catalog
- **WHEN** the loaded list holds two products with the same ID
- **THEN** the first one is used

#### Scenario: Unknown ID
- **WHEN** the state is `.loaded` and the ID is not in the list
- **THEN** `unknownProduct` is thrown and the cart is unchanged

#### Scenario: Not loaded
- **WHEN** the state is `.idle` or `.failed`
- **THEN** `add(id:)` throws `unknownProduct` and the cart is unchanged

### Requirement: Cart errors propagate through add
Errors thrown by the cart while adding a found product SHALL propagate unchanged and leave the cart unchanged.

#### Scenario: Conflicting catalog entry
- **WHEN** the loaded list contains an invalid product (for example an empty name) and it is added
- **THEN** `invalidProduct` is thrown and the cart is unchanged

### Requirement: Remove delegates to the cart in any state
`remove(id:)` SHALL decrement or remove the matching cart line regardless of catalog state, and SHALL throw `CartError.unknownProduct` for an ID not in the cart.

#### Scenario: Remove after failed reload
- **WHEN** an item was added, a later reload fails, and `remove(id:)` is called
- **THEN** the line's quantity is decremented or removed

#### Scenario: Remove unknown
- **WHEN** `remove(id:)` is called with an ID not in the cart
- **THEN** `unknownProduct` is thrown and the cart is unchanged
