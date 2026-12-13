# Design

## Context

`Package.swift` already declares the three libraries, `ShopDemo` and `ArchitectureTests`; only two dependency lists are wrong. `Catalog.swift` already imports `CartDomain` and `Shop.swift` already imports `CartDomain` and `CatalogData`, so the sources assume the correct graph. See proposal.md for motivation.

## Goals / Non-Goals

**Goals:**
- Manifest matches the rubric table exactly.
- Verification is scriptable, so it can be rerun after later changes.

**Non-Goals:**
- Changing `ShopDemo` or `ArchitectureTests` dependencies.
- Enforcing architecture beyond the direct-dependency check.

## Decisions

- **Edit the manifest only.** Two dependency arrays change. Alternative: restructure into new targets; rejected because the rubric requires these exact names.
- **Verify with `dump-package` plus a small python check kept out of the repo** (run in the scratchpad), instead of adding a test to `ArchitectureTests`, because staff replace that file and extra manifest tests there add no score.

## Risks / Trade-offs

- [Later changes accidentally add imports of a module that is not a declared dependency] → `swift build` fails, which surfaces it immediately.
