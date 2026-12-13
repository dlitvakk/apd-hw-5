import XCTest
import CartDomain
import CatalogData
import ShoppingApp

final class ShopTests: XCTestCase {
    private let apple = Product(id: "a", name: "Apple", priceCents: 125)
    private let tea = Product(id: "t", name: "Tea", priceCents: 340)

    private struct SourceError: Error {}

    /// Scriptable source that counts calls and can inspect the shop while loading.
    private final class StubSource: CatalogSource {
        var result: Result<[Product], Error>
        var calls = 0
        var onLoad: (() -> Void)?
        init(_ result: Result<[Product], Error>) { self.result = result }
        func load() throws -> [Product] {
            calls += 1
            onLoad?()
            return try result.get()
        }
    }

    private func lines(_ shop: Shop) -> [CartLine] { shop.cart.lines }

    // MARK: initial state

    func testInitialStateIsIdleWithEmptyCartAndSourceNotCalled() {
        let source = StubSource(.success([apple]))
        let shop = Shop(source: source)
        XCTAssertEqual(shop.catalogState, .idle)
        XCTAssertTrue(shop.cart.lines.isEmpty)
        XCTAssertEqual(source.calls, 0)
    }

    // MARK: reload

    func testReloadLoadsProductsInSourceOrderFromInjectedSource() {
        let source = StubSource(.success([tea, apple]))
        let shop = Shop(source: source)
        shop.reload()
        XCTAssertEqual(shop.catalogState, .loaded([tea, apple]))
        XCTAssertEqual(source.calls, 1)
    }

    func testReloadWithEmptyCatalogIsLoadedEmpty() {
        let shop = Shop(source: StubSource(.success([])))
        shop.reload()
        XCTAssertEqual(shop.catalogState, .loaded([]))
    }

    func testEachReloadCallsSourceOnceAndUsesLatestResult() {
        let source = StubSource(.success([apple]))
        let shop = Shop(source: source)
        shop.reload()
        source.result = .success([tea])
        shop.reload()
        XCTAssertEqual(source.calls, 2)
        XCTAssertEqual(shop.catalogState, .loaded([tea]))
    }

    func testLoadingIsObservableInsideSource() {
        let source = StubSource(.success([apple]))
        let shop = Shop(source: source)
        var seen: [CatalogState] = []
        source.onLoad = { seen.append(shop.catalogState) }
        shop.reload()
        XCTAssertEqual(seen, [.loading])
        XCTAssertEqual(shop.catalogState, .loaded([apple]))
    }

    func testLoadingIsObservedWhenReloadingFromLoadedAndFromFailed() {
        let source = StubSource(.success([apple]))
        let shop = Shop(source: source)
        shop.reload()
        var seen: [CatalogState] = []
        source.onLoad = { seen.append(shop.catalogState) }
        shop.reload()
        source.result = .failure(SourceError())
        shop.reload()
        shop.reload()
        XCTAssertEqual(seen, [.loading, .loading, .loading])
    }

    func testSourceFailureSetsFailedAndDoesNotThrow() {
        let shop = Shop(source: StubSource(.failure(SourceError())))
        shop.reload()
        XCTAssertEqual(shop.catalogState, .failed)
    }

    func testLoadedShopBecomesFailedWhenReloadFailsThenRecovers() {
        let source = StubSource(.success([apple]))
        let shop = Shop(source: source)
        shop.reload()
        source.result = .failure(SourceError())
        shop.reload()
        XCTAssertEqual(shop.catalogState, .failed)
        source.result = .success([tea])
        shop.reload()
        XCTAssertEqual(shop.catalogState, .loaded([tea]))
    }

    func testWorksWithRealLocalAndRemoteCatalogs() {
        let json = Data(#"[{"id":"a","name":"Apple","priceCents":125}]"#.utf8)
        let local = Shop(source: LocalCatalog(data: json))
        local.reload()
        XCTAssertEqual(local.catalogState, .loaded([apple]))
        let remote = Shop(source: RemoteCatalog(fetch: { json }))
        remote.reload()
        XCTAssertEqual(remote.catalogState, .loaded([apple]))
        let bad = Shop(source: LocalCatalog(data: Data("nope".utf8)))
        bad.reload()
        XCTAssertEqual(bad.catalogState, .failed)
    }

    // MARK: add

    func testAddFromLoadedCatalogUpdatesCart() throws {
        let shop = Shop(source: StubSource(.success([apple, tea])))
        shop.reload()
        try shop.add(id: "t")
        try shop.add(id: "t")
        try shop.add(id: "a")
        XCTAssertEqual(lines(shop), [CartLine(product: tea, quantity: 2), CartLine(product: apple, quantity: 1)])
        XCTAssertEqual(try shop.cart.subtotalCents(), 2 * 340 + 125)
    }

    func testAddUsesFirstProductWithDuplicateId() throws {
        let twin = Product(id: "a", name: "Other Apple", priceCents: 999)
        let shop = Shop(source: StubSource(.success([apple, twin])))
        shop.reload()
        try shop.add(id: "a")
        XCTAssertEqual(lines(shop), [CartLine(product: apple, quantity: 1)])
    }

    func testAddUnknownIdThrowsAndLeavesCartUnchanged() throws {
        let shop = Shop(source: StubSource(.success([apple])))
        shop.reload()
        try shop.add(id: "a")
        let before = lines(shop)
        XCTAssertThrowsError(try shop.add(id: "zzz")) { XCTAssertEqual($0 as? CartError, .unknownProduct) }
        XCTAssertEqual(lines(shop), before)
    }

    func testAddFromIdleThrowsUnknownProduct() {
        let shop = Shop(source: StubSource(.success([apple])))
        XCTAssertThrowsError(try shop.add(id: "a")) { XCTAssertEqual($0 as? CartError, .unknownProduct) }
        XCTAssertTrue(shop.cart.lines.isEmpty)
    }

    func testAddFromFailedThrowsUnknownProduct() {
        let shop = Shop(source: StubSource(.failure(SourceError())))
        shop.reload()
        XCTAssertThrowsError(try shop.add(id: "a")) { XCTAssertEqual($0 as? CartError, .unknownProduct) }
        XCTAssertTrue(shop.cart.lines.isEmpty)
    }

    func testAddFromFailedReloadAfterLoadThrowsEvenForPreviouslyLoadedId() throws {
        let source = StubSource(.success([apple]))
        let shop = Shop(source: source)
        shop.reload()
        source.result = .failure(SourceError())
        shop.reload()
        XCTAssertThrowsError(try shop.add(id: "a")) { XCTAssertEqual($0 as? CartError, .unknownProduct) }
    }

    func testAddWhileLoadingThrowsUnknownProduct() {
        let source = StubSource(.success([apple]))
        let shop = Shop(source: source)
        shop.reload()
        var thrown: Error?
        source.onLoad = { do { try shop.add(id: "a") } catch { thrown = error } }
        shop.reload()
        XCTAssertEqual(thrown as? CartError, .unknownProduct)
        XCTAssertTrue(shop.cart.lines.isEmpty)
    }

    func testCartErrorsPropagateThroughAdd() {
        let invalid = Product(id: "x", name: "", priceCents: 1)
        let shop = Shop(source: StubSource(.success([invalid])))
        shop.reload()
        XCTAssertThrowsError(try shop.add(id: "x")) { XCTAssertEqual($0 as? CartError, .invalidProduct) }
        XCTAssertTrue(shop.cart.lines.isEmpty)
    }

    // MARK: reload and cart

    func testReloadNeverChangesCart() throws {
        let source = StubSource(.success([apple]))
        let shop = Shop(source: source)
        shop.reload()
        try shop.add(id: "a")
        try shop.add(id: "a")
        let before = lines(shop)
        shop.reload()
        XCTAssertEqual(lines(shop), before)
        source.result = .failure(SourceError())
        shop.reload()
        XCTAssertEqual(lines(shop), before)
        source.result = .success([])
        shop.reload()
        XCTAssertEqual(lines(shop), before)
    }

    // MARK: remove

    func testRemoveDelegatesToCartInAnyState() throws {
        let source = StubSource(.success([apple]))
        let shop = Shop(source: source)
        shop.reload()
        try shop.add(id: "a")
        try shop.add(id: "a")
        source.result = .failure(SourceError())
        shop.reload()
        XCTAssertEqual(shop.catalogState, .failed)
        try shop.remove(id: "a")
        XCTAssertEqual(lines(shop), [CartLine(product: apple, quantity: 1)])
        try shop.remove(id: "a")
        XCTAssertTrue(shop.cart.lines.isEmpty)
    }

    func testRemoveWorksFromIdleOnlyIfCartHasTheLine() {
        let shop = Shop(source: StubSource(.success([apple])))
        XCTAssertEqual(shop.catalogState, .idle)
        XCTAssertThrowsError(try shop.remove(id: "a")) { XCTAssertEqual($0 as? CartError, .unknownProduct) }
    }

    func testRemoveUnknownLeavesCartUnchanged() throws {
        let shop = Shop(source: StubSource(.success([apple])))
        shop.reload()
        try shop.add(id: "a")
        let before = lines(shop)
        XCTAssertThrowsError(try shop.remove(id: "nope")) { XCTAssertEqual($0 as? CartError, .unknownProduct) }
        XCTAssertEqual(lines(shop), before)
    }
}
