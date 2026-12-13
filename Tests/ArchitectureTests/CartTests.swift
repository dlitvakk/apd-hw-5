import XCTest
@testable import CartDomain

final class CartTests: XCTestCase {
    private let apple = Product(id: "a", name: "Apple", priceCents: 125)
    private let tea = Product(id: "t", name: "Tea", priceCents: 340)
    private let gum = Product(id: "g", name: "Gum", priceCents: 0)

    private func ids(_ cart: Cart) -> [String] { cart.lines.map(\.product.id) }
    private func quantities(_ cart: Cart) -> [Int] { cart.lines.map(\.quantity) }


    func testNewCartIsEmpty() throws {
        let cart = Cart()
        XCTAssertTrue(cart.lines.isEmpty)
        XCTAssertEqual(try cart.subtotalCents(), 0)
    }

    func testAddAppendsInFirstAdditionOrderWithQuantityOne() throws {
        var cart = Cart()
        try cart.add(tea)
        try cart.add(apple)
        XCTAssertEqual(ids(cart), ["t", "a"])
        XCTAssertEqual(quantities(cart), [1, 1])
    }

    func testAddingIdenticalProductIncrementsAndKeepsPosition() throws {
        var cart = Cart()
        try cart.add(apple)
        try cart.add(tea)
        try cart.add(apple)
        XCTAssertEqual(ids(cart), ["a", "t"])
        XCTAssertEqual(quantities(cart), [2, 1])
    }

    func testRemoveDecrementsThenDropsLine() throws {
        var cart = Cart()
        try cart.add(apple)
        try cart.add(apple)
        try cart.remove(id: "a")
        XCTAssertEqual(quantities(cart), [1])
        try cart.remove(id: "a")
        XCTAssertTrue(cart.lines.isEmpty)
    }

    func testReAddingRemovedProductGoesToEnd() throws {
        var cart = Cart()
        try cart.add(apple)
        try cart.add(tea)
        try cart.remove(id: "a")
        try cart.add(apple)
        XCTAssertEqual(ids(cart), ["t", "a"])
        XCTAssertEqual(quantities(cart), [1, 1])
    }

    func testRemovingUnknownIdThrowsAndLeavesCartUnchanged() throws {
        var cart = Cart()
        try cart.add(apple)
        let before = cart.lines
        XCTAssertThrowsError(try cart.remove(id: "nope")) {
            XCTAssertEqual($0 as? CartError, .unknownProduct)
        }
        XCTAssertEqual(cart.lines, before)
    }

    func testRemovingFromEmptyCartThrowsUnknownProduct() {
        var cart = Cart()
        XCTAssertThrowsError(try cart.remove(id: "a")) {
            XCTAssertEqual($0 as? CartError, .unknownProduct)
        }
    }

    // MARK: subtotal

    func testSubtotalSumsQuantityTimesPrice() throws {
        var cart = Cart()
        try cart.add(apple)
        try cart.add(apple)
        try cart.add(tea)
        XCTAssertEqual(try cart.subtotalCents(), 2 * 125 + 340)
    }

    func testZeroPriceProductIsAllowedAndContributesNothing() throws {
        var cart = Cart()
        try cart.add(gum)
        try cart.add(gum)
        XCTAssertEqual(try cart.subtotalCents(), 0)
        XCTAssertEqual(quantities(cart), [2])
    }

    func testSubtotalAfterRemoval() throws {
        var cart = Cart()
        try cart.add(apple)
        try cart.add(tea)
        try cart.remove(id: "t")
        XCTAssertEqual(try cart.subtotalCents(), 125)
    }


    private func assertRejected(_ product: Product, in cart: Cart, file: StaticString = #filePath, line: UInt = #line) {
        var copy = cart
        let before = copy.lines
        XCTAssertThrowsError(try copy.add(product), file: file, line: line) {
            XCTAssertEqual($0 as? CartError, .invalidProduct, file: file, line: line)
        }
        XCTAssertEqual(copy.lines, before, "cart must be unchanged", file: file, line: line)
    }

    func testInvalidProductsAreRejectedAndCartUnchanged() throws {
        var cart = Cart()
        try cart.add(apple)
        try cart.add(apple)
        assertRejected(Product(id: "", name: "X", priceCents: 1), in: cart)
        assertRejected(Product(id: "x", name: "", priceCents: 1), in: cart)
        assertRejected(Product(id: "x", name: "X", priceCents: -1), in: cart)
        assertRejected(Product(id: "a", name: "Other", priceCents: 125), in: cart)   // same id, different name
        assertRejected(Product(id: "a", name: "Apple", priceCents: 126), in: cart)   // same id, different price
    }

    func testInvalidProductIntoEmptyCartLeavesItEmpty() {
        assertRejected(Product(id: "", name: "", priceCents: -5), in: Cart())
    }

    func testWhitespaceNameAndZeroPriceAreValid() throws {
        var cart = Cart()
        try cart.add(Product(id: "w", name: "   ", priceCents: 0))
        XCTAssertEqual(ids(cart), ["w"])
    }

    func testSingleLineTotalOverflowThrows() throws {
        var cart = Cart()
        let big = Product(id: "big", name: "Big", priceCents: Int.max)
        try cart.add(big)
        XCTAssertEqual(try cart.subtotalCents(), Int.max)
        try cart.add(big)
        XCTAssertThrowsError(try cart.subtotalCents()) {
            XCTAssertEqual($0 as? CartError, .overflow)
        }
    }

    func testRunningSumOverflowThrows() throws {
        var cart = Cart()
        let half = Int.max / 2 + 1
        try cart.add(Product(id: "1", name: "One", priceCents: half))
        try cart.add(Product(id: "2", name: "Two", priceCents: half))
        XCTAssertThrowsError(try cart.subtotalCents()) {
            XCTAssertEqual($0 as? CartError, .overflow)
        }
    }

    func testQuantityIncrementOverflowThrowsAndLeavesCartUnchanged() {
        var cart = Cart(lines: [CartLine(product: apple, quantity: Int.max)])
        let before = cart.lines
        XCTAssertThrowsError(try cart.add(apple)) {
            XCTAssertEqual($0 as? CartError, .overflow)
        }
        XCTAssertEqual(cart.lines, before)
    }

    func testQuantityJustBelowMaxStillIncrements() throws {
        var cart = Cart(lines: [CartLine(product: apple, quantity: Int.max - 1)])
        try cart.add(apple)
        XCTAssertEqual(quantities(cart), [Int.max])
    }
}
