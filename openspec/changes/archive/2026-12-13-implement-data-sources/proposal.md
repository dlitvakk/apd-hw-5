# Proposal

## Why

The rubric's "Data sources" category (2 points) is stubbed: `LocalCatalog.load()` and `RemoteCatalog.load()` always return `[]`, ignoring their input. `Shop` (next change) depends on real catalogs, and the demo app loads its products from `LocalCatalog`.

## What Changes

- `LocalCatalog(data:)` keeps the data and, on `load()`, decodes it as a top-level JSON array of `Product` (keys `id`, `name`, `priceCents`), preserving order.
- `RemoteCatalog(fetch:)` keeps the injected closure and, on each `load()`, calls it exactly once and decodes the result the same way.
- Decoding and transport errors propagate unchanged.
- Neither performs validation beyond Codable, caching, retries or network calls.
- Add our own tests in a new test file.

Rubric target: Data sources, 2 points (1 local decoding and malformed JSON, 1 remote injection, once per load, and failures).

Out of scope: the `CatalogSource` protocol and public signatures (unchanged), `Shop`, product validation (that belongs to `Cart`).

## Capabilities

### New Capabilities
- `catalog-data-sources`: loading a product list from local data and from an injected remote fetch.

### Modified Capabilities

## Impact

- `Sources/CatalogData/Catalog.swift` (bodies and stored properties only).
- New file `Tests/ArchitectureTests/CatalogTests.swift`.
- No manifest or public API changes.
