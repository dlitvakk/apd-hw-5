# Proposal

## Why

The rubric (TASKS_AND_GRADES.md, "Module boundaries", 3 points) checks the direct target dependencies in `swift package dump-package`. The starter manifest does not match: `CatalogData` has no dependencies (needs `CartDomain`) and `ShoppingApp` lacks `CatalogData`. This is the first change because every later change needs the correct module graph to compile.

## What Changes

- `CatalogData` gains a direct dependency on `CartDomain`.
- `ShoppingApp` gains a direct dependency on `CatalogData` (keeps `CartDomain`).
- `CartDomain` stays dependency-free.
- `ArchitectureTests` and `ShopDemo` are kept as they are.
- Add a local check that the dump-package output matches the table in the rubric.

Rubric target: Module boundaries, 3 points (1 point per target row).

Out of scope: any behavior in the three modules (later changes), CI changes, new targets or external packages.

## Capabilities

### New Capabilities
- `module-boundaries`: the required target names and direct target dependencies of the Swift package.

### Modified Capabilities

## Impact

- `Package.swift` only.
- `swift build` and `swift package dump-package` output change; no source files change.
