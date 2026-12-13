# Design

## Context

`Shop` is a final class with `private(set)` `catalogState` and `cart`, so only its own methods mutate them. `reload()` is synchronous and non-throwing by contract. The SwiftUI shell reads these properties and forces redraws itself, so no observation machinery is needed. See proposal.md for scope.

## Goals / Non-Goals

**Goals:**
- State transitions exactly as the rubric states: `.idle`, `.loading`, then `.loaded` or `.failed`.
- Everything about the cart is delegated to `Cart`, with no duplicated rules.

**Non-Goals:**
- `ObservableObject`, async loading, cancellation or error details in `.failed` (the enum case has no payload and must not change).

## Decisions

- **Store the source as `private let source: any CatalogSource`.** The initializer keeps its signature.
- **`reload()`:** set `.loading`, `do { state = .loaded(try source.load()) } catch { state = .failed }`. Setting `.loading` first and assigning the final state only after `load()` returns makes the loading state visible from inside the source.
- **`add(id:)`:** `guard case .loaded(let products) = catalogState, let product = products.first(where: { $0.id == id }) else { throw .unknownProduct }`, then `try cart.add(product)`. `Cart.add` already leaves state unchanged on failure.
- **`remove(id:)`:** `try cart.remove(id: id)`, with no catalog check.
- **Testing `.loading`:** the source needs the shop it belongs to, which does not exist yet at construction. Use a small box class set after the shop is created and a weak or plain reference read inside `load()`.

## Risks / Trade-offs

- [Reload while loading, called re-entrantly from the source] → not specified by the rubric; behavior is simply sequential and not guarded.
- [A catalog product with invalid data surfaces `invalidProduct` from `add`] → intended: the catalog layer does not validate, the cart does.
