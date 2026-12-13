# Tasks

## 1. Loading state

- [x] 1.1 Create `Tests/ArchitectureTests/ShopTests.swift` with tests for the initial state (idle, empty cart, source not called), successful reload, empty catalog, source called once per reload, `.loading` seen from inside the source (including a reload from `.loaded`), failure to `.failed`, and recovery after failure; verify they fail against the stub with `swift test --filter ShopTests`
- [x] 1.2 Implement the stored source and `reload()` in `Sources/ShoppingApp/Shop.swift`; verify the loading-state tests and the starter `testInjectedCatalogPopulatesShop` pass

## 2. Cart through the shop

- [x] 2.1 Add tests for add from `.loaded` (incrementing quantity), first match with duplicate IDs, unknown ID, add from `.idle`, `.loading` and `.failed` throwing `unknownProduct`, `invalidProduct` propagation, unchanged cart after each error, reload not changing the cart on success or failure, and remove in every state including unknown removal; verify they fail against the stub
- [x] 2.2 Implement `add(id:)` and `remove(id:)`; verify all ShopTests pass

## 3. Integration

- [x] 3.1 Run the full `swift test` and confirm every test passes, then `swift run ShopDemo` builds and launches (stop it afterwards); run `swift package dump-package` and confirm the module table is unchanged

## Workflow follow-up

- Run `openspec validate implement-shop-state --strict`.
- Archive the change after review.
