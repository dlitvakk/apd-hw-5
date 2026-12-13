import XCTest
@testable import CartDomain

final class CheckoutTests: XCTestCase {
    private let apple = Product(id: "a", name: "Apple", priceCents: 125)
    private let tea = Product(id: "t", name: "Tea", priceCents: 340)

    private final class SpyStrategy: DiscountStrategy {
        let discount: Int
        private(set) var receivedSubtotals: [Int] = []
        init(_ discount: Int) { self.discount = discount }
        func discountCents(for subtotalCents: Int) -> Int {
            receivedSubtotals.append(subtotalCents)
            return discount
        }
    }

    private struct PercentOff: DiscountStrategy {
        let percent: Int
        func discountCents(for subtotalCents: Int) -> Int { subtotalCents * percent / 100 }
    }

    private func cart(_ products: [Product]) throws -> Cart {
        var cart = Cart()
        for p in products { try cart.add(p) }
        return cart
    }

    func testTotalIsSubtotalMinusDiscount() throws {
        let c = try cart([apple, apple, tea])   // 590
        XCTAssertEqual(try checkoutTotal(cart: c, strategy: SpyStrategy(90)), 500)
    }

    func testDifferentStrategiesGiveDifferentTotals() throws {
        let c = try cart([apple, apple, tea])   // 590
        XCTAssertEqual(try checkoutTotal(cart: c, strategy: PercentOff(percent: 10)), 531)
        XCTAssertEqual(try checkoutTotal(cart: c, strategy: PercentOff(percent: 0)), 590)
        XCTAssertEqual(try checkoutTotal(cart: c, strategy: PercentOff(percent: 100)), 0)
    }

    func testStrategyCalledExactlyOnceWithSubtotal() throws {
        let spy = SpyStrategy(10)
        _ = try checkoutTotal(cart: try cart([apple, tea]), strategy: spy)
        XCTAssertEqual(spy.receivedSubtotals, [465])
    }

    func testBoundaryDiscountsAreValid() throws {
        let c = try cart([apple, tea])          // 465
        XCTAssertEqual(try checkoutTotal(cart: c, strategy: SpyStrategy(0)), 465)
        XCTAssertEqual(try checkoutTotal(cart: c, strategy: SpyStrategy(465)), 0)
        XCTAssertEqual(try checkoutTotal(cart: c, strategy: SpyStrategy(464)), 1)
    }

    func testNegativeDiscountIsInvalid() throws {
        let spy = SpyStrategy(-1)
        XCTAssertThrowsError(try checkoutTotal(cart: try cart([apple]), strategy: spy)) {
            XCTAssertEqual($0 as? CheckoutError, .invalidDiscount)
        }
        XCTAssertEqual(spy.receivedSubtotals.count, 1)
    }

    func testDiscountAboveSubtotalIsInvalid() throws {
        XCTAssertThrowsError(try checkoutTotal(cart: try cart([apple]), strategy: SpyStrategy(126))) {
            XCTAssertEqual($0 as? CheckoutError, .invalidDiscount)
        }
        XCTAssertThrowsError(try checkoutTotal(cart: try cart([apple]), strategy: SpyStrategy(Int.max))) {
            XCTAssertEqual($0 as? CheckoutError, .invalidDiscount)
        }
        XCTAssertThrowsError(try checkoutTotal(cart: try cart([apple]), strategy: SpyStrategy(Int.min))) {
            XCTAssertEqual($0 as? CheckoutError, .invalidDiscount)
        }
    }

    func testEmptyCart() throws {
        XCTAssertEqual(try checkoutTotal(cart: Cart(), strategy: SpyStrategy(0)), 0)
        XCTAssertThrowsError(try checkoutTotal(cart: Cart(), strategy: SpyStrategy(1))) {
            XCTAssertEqual($0 as? CheckoutError, .invalidDiscount)
        }
    }

    func testCartOverflowPropagatesWithoutCallingStrategy() throws {
        let big = Product(id: "big", name: "Big", priceCents: Int.max)
        var c = Cart()
        try c.add(big)
        try c.add(big)
        let spy = SpyStrategy(0)
        XCTAssertThrowsError(try checkoutTotal(cart: c, strategy: spy)) {
            XCTAssertEqual($0 as? CartError, .overflow)
        }
        XCTAssertTrue(spy.receivedSubtotals.isEmpty)
    }

    func testCheckoutDoesNotModifyCart() throws {
        let c = try cart([apple, tea])
        let before = c.lines
        _ = try checkoutTotal(cart: c, strategy: SpyStrategy(5))
        XCTAssertThrowsError(try checkoutTotal(cart: c, strategy: SpyStrategy(-5)))
        XCTAssertEqual(c.lines, before)
    }
}
