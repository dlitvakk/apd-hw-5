# module-boundaries Specification

## Purpose
Defines the module graph of the shopping package so the domain, data and application layers stay separated and the staff grader can import and run all three modules.

## Requirements

### Requirement: CartDomain has no target dependencies
The package SHALL contain a target named `CartDomain` whose direct target dependencies are empty.

#### Scenario: CartDomain dependency list
- **WHEN** `swift package dump-package` is run
- **THEN** the `CartDomain` target lists no target dependencies

### Requirement: CatalogData depends only on CartDomain
The package SHALL contain a target named `CatalogData` whose direct target dependencies are exactly `CartDomain`.

#### Scenario: CatalogData dependency list
- **WHEN** `swift package dump-package` is run
- **THEN** the `CatalogData` target lists exactly one target dependency, `CartDomain`

### Requirement: ShoppingApp depends on CartDomain and CatalogData
The package SHALL contain a target named `ShoppingApp` whose direct target dependencies are exactly `CartDomain` and `CatalogData`.

#### Scenario: ShoppingApp dependency list
- **WHEN** `swift package dump-package` is run
- **THEN** the `ShoppingApp` target lists exactly the target dependencies `CartDomain` and `CatalogData`

### Requirement: Test and demo targets are retained
The package SHALL keep the `ArchitectureTests` target depending on all three modules, MAY keep `ShopDemo`, and MUST NOT add dependencies to the three graded targets beyond those above.

#### Scenario: Staff tests import all modules
- **WHEN** a test target depending on `CartDomain`, `CatalogData` and `ShoppingApp` is built
- **THEN** it can import and execute all three modules

#### Scenario: No extra dependencies
- **WHEN** the manifest is inspected
- **THEN** none of the three graded targets declares a product, package or target dependency other than those listed above
