# Design

## Context

`Catalog.swift` already declares `CatalogSource`, `LocalCatalog` and `RemoteCatalog` with public initializers that discard their arguments. `Product` is already Codable with synthesized keys `id`, `name`, `priceCents`. See proposal.md for scope.

## Goals / Non-Goals

**Goals:**
- One decoding path shared by both sources, so they cannot drift apart.
- Errors surface exactly as thrown, with no wrapping.

**Non-Goals:**
- Custom error types, validation, date or key strategies.

## Decisions

- **Decode on `load()`, not in `init`.** The initializers are non-throwing (public signatures must not change), so malformed data can only surface from `load()`.
- **A private file-level function** `decodeProducts(_ data: Data) throws -> [Product]` using a default `JSONDecoder` and `[Product].self`. Alternative: a protocol extension on `CatalogSource`; rejected because it would add public API surface.
- **Store state as `private let`** (the `Data`, or the closure). The closure is `@escaping` already, so it can be stored; it is invoked only inside `load()`.
- **Default `JSONDecoder` strategies.** Synthesized Codable gives the exact-key behavior the rubric names, and unknown extra keys are ignored, which the rubric does not forbid.
- **Tests use a local error type** and compare it with a `Equatable` conformance to prove errors are the closure's own, not wrapped.

## Risks / Trade-offs

- [Structs capturing a closure are not `Sendable`-checked] → acceptable on Swift 5.9 tools, no strict concurrency flags are set.
- [Tests count closure calls with a captured counter] → use a small reference-type box to avoid mutating a captured `var` across escaping boundaries.
