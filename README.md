# Homework 5: Modular Shopping Cart

A small macOS shopping app split into three Swift modules, built from the course starter. The public contract and grading rubric are in [TASKS_AND_GRADES.md](TASKS_AND_GRADES.md).

## Modules

| Module | Depends on | Responsibility |
|---|---|---|
| `CartDomain` | none | `Product`, `Cart` (add, remove, order, quantities, subtotal, overflow), `DiscountStrategy` and `checkoutTotal` |
| `CatalogData` | `CartDomain` | `CatalogSource`, `LocalCatalog` (JSON data) and `RemoteCatalog` (injected fetch closure) |
| `ShoppingApp` | `CartDomain`, `CatalogData` | `Shop`: catalog loading state (`idle`, `loading`, `loaded`, `failed`) and cart actions |
| `ShopDemo` | all three | SwiftUI demo shell (not graded) |

All money is integer cents. Arithmetic overflow throws `CartError.overflow` instead of wrapping.

## Run and test

Requires a Mac with Xcode's Swift toolchain and macOS 13 or later.

```sh
swift test            # 62 tests, no network needed
swift run ShopDemo    # demo app
```

In Xcode, choose the `ShopDemo` scheme with the **My Mac** destination. The console line "Cannot index window tabs due to missing main bundle identifier" is a harmless macOS warning for apps run outside an app bundle.

The demo loads its catalog on launch, shows the cart as a receipt, and has an optional 10% promo that goes through `checkoutTotal`. It uses the Inter font, bundled in `Sources/ShopDemo/Fonts/` under the SIL Open Font License (license file included), so no font needs to be installed.

## Tests

Tests live in `Tests/ArchitectureTests/`:

- `CartTests`: cart behavior, validation, unchanged state after errors, overflow (uses `@testable import` for one internal initializer)
- `CatalogTests`: local and remote loading, error propagation, one fetch per load
- `ShopTests`: state transitions, `.loading` observed from inside the source, add and remove through the shop
- `CheckoutTests`: discount strategy bonus
- `PublicTests`: the starter's example tests

## How this was built

The work was planned with [OpenSpec](https://github.com/Fission-AI/OpenSpec) and implemented with an AI coding agent (Claude Code). Each rubric category was a separate change (now in `openspec/changes/archive/`, with the resulting specs in `openspec/specs/`), with a proposal, a spec of requirements and scenarios, a design note and a task list. Tests were written first and checked to fail before the implementation. See [PLAN.md](PLAN.md) for the milestones and [AGENT_WORKLOG.md](AGENT_WORKLOG.md) for the record of agent use.

Submission instructions are in [SUBMISSION.md](SUBMISSION.md).
