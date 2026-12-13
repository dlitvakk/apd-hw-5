# Tasks

## 1. Local catalog

- [x] 1.1 Create `Tests/ArchitectureTests/CatalogTests.swift` with local tests (valid array in order, empty array, malformed JSON, non-array top level, missing key, wrong type, unvalidated values pass through); verify they fail against the stub with `swift test --filter CatalogTests`
- [x] 1.2 Implement a private `decodeProducts` helper and `LocalCatalog` storage and `load()` in `Sources/CatalogData/Catalog.swift`; verify the local tests pass

## 2. Remote catalog

- [x] 2.1 Add remote tests (closure not called at init, called once per load and twice after two loads, decoded order, closure error rethrown as the same error, malformed payload throws, closure called exactly once on failure); verify they fail against the stub
- [x] 2.2 Implement `RemoteCatalog` storage and `load()` using the shared helper; verify the remote tests pass

## 3. Integration

- [x] 3.1 Run the full `swift test` and confirm all CatalogTests and CartTests pass (the starter `Shop` test may still fail until the presentation change); run `swift package dump-package` and confirm the module table is unchanged

## Workflow follow-up

- Run `openspec validate implement-data-sources --strict`.
- Archive the change after review.
