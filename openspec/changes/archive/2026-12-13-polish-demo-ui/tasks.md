# Tasks

## 1. Restyle the demo

- [x] 1.1 Rework `ShopDemo.swift` layout (product list, cart with stepper-style add/remove, subtotal footer, empty/failed/loading states) and verify `swift build` succeeds
- [x] 1.2 Load the catalog on first appearance and surface thrown errors as a message; verify by launching `ShopDemo`: products appear without pressing Reload, and the app stays running
- [x] 1.3 Verify the rest is untouched: `swift test` passes all tests and `git diff --stat` shows only `ShopDemo.swift` changed for this change

- [x] 1.4 Add the demo-only 10% promo (private `DiscountStrategy` types in `ShopDemo.swift`) with subtotal, discount and total rows via `checkoutTotal`; verify `swift build` succeeds and, in the running app, Apple twice plus Tea shows subtotal $5.90, discount -$0.59, total $5.31
- [x] 1.5 Make the −/+ buttons clickable across their whole circle (`contentShape`); verify in the running app that both change the quantity
- [x] 1.6 Bundle Inter as a ShopDemo resource and register it at launch; verified the resource bundle contains the 3 TTFs and license, the font is not installed system-wide, and `NSFont(name:)` resolves after registering from the bundle; `swift package dump-package` module table unchanged

## Workflow follow-up

- Run `openspec validate polish-demo-ui --strict`.
- Archive the change after review.
