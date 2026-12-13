# Tasks

## 1. Restyle the demo

- [ ] 1.1 Rework `ShopDemo.swift` layout (product list, cart with stepper-style add/remove, subtotal footer, empty/failed/loading states) and verify `swift build` succeeds
- [ ] 1.2 Load the catalog on first appearance and surface thrown errors as a message; verify by launching `ShopDemo`: products appear without pressing Reload, and the app stays running
- [ ] 1.3 Verify the rest is untouched: `swift test` passes all tests and `git diff --stat` shows only `ShopDemo.swift` changed for this change

## Workflow follow-up

- Run `openspec validate polish-demo-ui --strict`.
- Archive the change after review.
