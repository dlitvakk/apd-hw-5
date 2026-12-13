# Tasks

## 1. Manifest

- [ ] 1.1 Set `CatalogData` dependencies to `["CartDomain"]` and `ShoppingApp` dependencies to `["CartDomain", "CatalogData"]` in `Package.swift`; verify `swift build` succeeds
- [ ] 1.2 Verify `swift package dump-package` shows exactly the dependency table from the rubric for the three targets (checked with a one-off script that prints each target's dependency names)
- [ ] 1.3 Verify `ArchitectureTests` still depends on all three modules and `swift test` builds and runs the starter tests (starter behavior tests may fail until later changes; build and discovery must succeed)

## Workflow follow-up

- Run `openspec validate fix-module-boundaries --strict`.
- Archive the change after review.
