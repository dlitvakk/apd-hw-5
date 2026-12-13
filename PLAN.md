# Plan

## Scope

Implement the published interfaces of the shopping package so that every behavior in `TASKS_AND_GRADES.md` is covered by a test: module boundaries, cart domain, data sources, presentation state, repository evidence and the discount bonus. The SwiftUI demo is explored and polished but not graded. No unpublished requirements are added and no public declarations are renamed or removed.

## Module responsibilities

- `CartDomain` (no dependencies): `Product`, `Cart`, errors, `DiscountStrategy`, `checkoutTotal`. Knows nothing about catalogs or UI.
- `CatalogData` (depends on `CartDomain`): turns JSON into `[Product]`, from supplied data or an injected fetch closure. No validation, caching, retries or network calls.
- `ShoppingApp` (depends on `CartDomain` and `CatalogData`): `Shop` holds the catalog state and the cart and delegates all cart rules to `Cart`.
- `ShopDemo`: presentation shell using only the public interfaces.

## Milestones

Each milestone is one OpenSpec change (archived under `openspec/changes/archive/`, with the resulting specs in `openspec/specs/`), done in this order:

| # | Change | Rubric category | Points |
|---|---|---|---|
| 1 | `fix-module-boundaries` | Module boundaries | 3 |
| 2 | `implement-cart-domain` | Cart domain | 3 |
| 3 | `implement-data-sources` | Data sources | 2 |
| 4 | `implement-shop-state` | Presentation state | 3 |
| 5 | `add-discount-checkout` | Bonus: discount strategy | 4 |
| 6 | `add-repo-evidence` | Repository evidence | 1 |
| 7 | `polish-demo-ui` | none (not scored) | 0 |

For every change: write the spec scenarios from the rubric text, write tests and watch them fail, implement, run the full `swift test`, confirm the module dependency table is unchanged.

## Key decisions

- Validate first, then mutate, so any thrown error leaves the cart unchanged.
- Detect overflow with the standard library's reporting-overflow operations instead of trapping or wrapping.
- Add an internal `Cart(lines:)` initializer for tests, rather than a public one, so the quantity-overflow path can be tested without widening the public API.
- `checkoutTotal` computes the subtotal first (so overflow is thrown before the strategy is called), calls the strategy once, then validates the discount before subtracting.
- Concrete discount types are not added to the library; the demo defines its own private ones.

## Acceptance checks

- `swift test` passes (62 tests at the time of writing) with no network.
- `swift package dump-package` shows: `CartDomain` none, `CatalogData` `CartDomain`, `ShoppingApp` `CartDomain` and `CatalogData`; `ArchitectureTests` still depends on all three.
- `swift run ShopDemo` launches.
- `README.md`, `PLAN.md` and `AGENT_WORKLOG.md` are non-empty.
- `openspec validate --strict` passes for every change.
- CI (`swift test` on a macOS runner) is green on the submitted commit.
