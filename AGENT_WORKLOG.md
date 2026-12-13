# Agent worklog

An AI agent was used for this assignment.

## Tools

- Claude Code (CLI), model Claude Sonnet 5.5, running locally in this repository.
- OpenSpec 1.17.0 for spec-driven planning; its Claude commands and skills are in `.claude/`, and its artifacts in `openspec/`.
- A frontend-design skill was consulted for the demo UI.
- Swift toolchain (`swift build`, `swift test`) for all verification.

## How the work was run

The student gave short, step-by-step instructions ("read tasks_and_grades", "let's create an openspec approach", "yes, let's go", "also make it more beautiful", and similar). For each rubric category the agent proposed an OpenSpec change (proposal, spec scenarios, design, tasks), the student approved it, then the agent implemented it test-first. The student ran the commits and the app.

## Prompts and material outputs

| Step | Student request (paraphrased) | Agent output |
|---|---|---|
| 1 | Read the rubric file | Summary of the 16-point contract; noticed the manifest dependencies were wrong |
| 2 | Set up OpenSpec | `openspec init` for Claude Code; filled `openspec/config.yaml` with project constraints |
| 3 | Module boundaries | Change `fix-module-boundaries`; two dependency lists corrected in `Package.swift` |
| 4 | Cart domain | Change `implement-cart-domain`; `Cart` add/remove/subtotal, 17 tests |
| 5 | Data sources | Change `implement-data-sources`; local and remote catalogs, 13 tests |
| 6 | Presentation state | Change `implement-shop-state`; `Shop`, 21 tests |
| 7 | Bonus and nicer UI | Changes `add-discount-checkout` (9 tests) and `polish-demo-ui` (restyled demo, demo-only 10% promo, bundled Inter font) |
| 8 | Repo evidence | Change `add-repo-evidence`; this file, `README.md`, `PLAN.md` |

## Decisions made

- Overflow: use reporting-overflow arithmetic. Quantity overflow cannot be reached through the public API, so an internal `Cart(lines:)` initializer plus `@testable import` is used by our tests only.
- `checkoutTotal` checks cart overflow before calling the strategy, and validates the discount before subtracting.
- The library defines no concrete discount types; the demo has private ones.
- The font (Inter, SIL OFL) was downloaded from its official release and bundled as a `ShopDemo`-only resource, rather than copied from other apps on the machine. This edits only the `ShopDemo` line of `Package.swift`.
- The edit to the provided `ShopDemo.swift` is unscored and allowed by the rubric.

## Mistakes and corrections

- The agent first blamed the missing demo window on the app running as a background process. That diagnosis read a stale process started by Xcode; the student then confirmed the window existed. The agent's temporary edit to `ShopDemo.swift` for it was reverted.
- The first version of the demo's −/+ buttons had a hit area that was only the circle outline, and the student reported they did not respond. The agent added a full-circle hit area and a faint fill. Not confirmed in the running app at the time of writing.
- The discount was initially left out of the demo UI; the student asked where it was, and the agent added the demo-only promo.
- The agent could not take screenshots (screen capture was not permitted), so visual quality was not checked by the agent.

## Inspection and verification

- Test-first: for the cart, catalog, shop and checkout changes, the new tests were run against the stubs and failed (for example, 27 failures for the shop tests) before the implementation was written.
- Latest full run: `swift test` executed 62 tests with 0 failures (Cart 17, Catalog 13, Shop 21, Checkout 9, starter public tests 2).
- `swift package dump-package` after each change: `CartDomain` none, `CatalogData` `CartDomain`, `ShoppingApp` `CartDomain` and `CatalogData`, `ArchitectureTests` all three.
- `openspec validate <change> --strict` passed for every change when it was created.
- `swift build` and `swift build -c release` succeed.
- Human checks reported by the student: the demo window opens when run from Xcode (scheme `ShopDemo`, My Mac), and the student confirmed the UI (the −/+ buttons, the 10% promo and the Inter font) in the running app after the fixes.
- CI: the GitHub Actions run "Swift tests" #2 on commit `5ffc84a` ("polished ui") passed in 45s, per a screenshot from the student. That commit predates the documentation files and the OpenSpec archive, so CI on the final submitted commit is not yet verified, and neither is the submitted commit SHA.
- All seven OpenSpec changes were archived with `openspec archive`; the resulting main specs are in `openspec/specs/` (module-boundaries, cart-domain, catalog-data-sources, shop-presentation-state, discount-checkout).
