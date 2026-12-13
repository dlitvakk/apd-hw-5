import XCTest
import CartDomain
import CatalogData

final class CatalogTests: XCTestCase {
    private func data(_ json: String) -> Data { Data(json.utf8) }

    private let twoProducts = """
    [{"id":"b","name":"B","priceCents":2},{"id":"a","name":"A","priceCents":1}]
    """

    private struct TransportError: Error, Equatable { let code: Int }

    /// Reference box so an escaping closure can count calls.
    private final class Counter { var value = 0 }

    // MARK: local

    func testLocalDecodesProductsInArrayOrder() throws {
        let products = try LocalCatalog(data: data(twoProducts)).load()
        XCTAssertEqual(products, [
            Product(id: "b", name: "B", priceCents: 2),
            Product(id: "a", name: "A", priceCents: 1),
        ])
    }

    func testLocalEmptyArrayLoadsEmptyList() throws {
        XCTAssertEqual(try LocalCatalog(data: data("[]")).load(), [])
    }

    func testLocalMalformedJSONThrows() {
        XCTAssertThrowsError(try LocalCatalog(data: data("[{\"id\":")).load())
        XCTAssertThrowsError(try LocalCatalog(data: Data()).load())
        XCTAssertThrowsError(try LocalCatalog(data: data("not json")).load())
    }

    func testLocalWrongShapeThrows() {
        XCTAssertThrowsError(try LocalCatalog(data: data(#"{"id":"a","name":"A","priceCents":1}"#)).load())
        XCTAssertThrowsError(try LocalCatalog(data: data(#"[{"id":"a","name":"A"}]"#)).load())
        XCTAssertThrowsError(try LocalCatalog(data: data(#"[{"id":"a","name":"A","priceCents":"1"}]"#)).load())
        XCTAssertThrowsError(try LocalCatalog(data: data(#"[{"id":"a","name":"A","price":1}]"#)).load())
    }

    func testLocalDecodingErrorIsADecodingError() {
        XCTAssertThrowsError(try LocalCatalog(data: data(#"[{"id":"a"}]"#)).load()) {
            XCTAssertTrue($0 is DecodingError, "expected DecodingError, got \($0)")
        }
    }

    func testLocalDoesNotValidateProducts() throws {
        let products = try LocalCatalog(data: data(#"[{"id":"","name":"","priceCents":-5}]"#)).load()
        XCTAssertEqual(products, [Product(id: "", name: "", priceCents: -5)])
    }

    func testLocalLoadIsRepeatable() throws {
        let catalog = LocalCatalog(data: data(twoProducts))
        XCTAssertEqual(try catalog.load(), try catalog.load())
    }

    // MARK: remote

    func testRemoteDoesNotCallClosureAtConstruction() {
        let counter = Counter()
        _ = RemoteCatalog(fetch: { counter.value += 1; return Data("[]".utf8) })
        XCTAssertEqual(counter.value, 0)
    }

    func testRemoteCallsClosureOncePerLoad() throws {
        let counter = Counter()
        let json = twoProducts
        let catalog = RemoteCatalog(fetch: { counter.value += 1; return Data(json.utf8) })
        _ = try catalog.load()
        XCTAssertEqual(counter.value, 1)
        _ = try catalog.load()
        XCTAssertEqual(counter.value, 2)
    }

    func testRemoteDecodesInOrder() throws {
        let json = twoProducts
        let products = try RemoteCatalog(fetch: { Data(json.utf8) }).load()
        XCTAssertEqual(products.map(\.id), ["b", "a"])
    }

    func testRemoteRethrowsTransportErrorExactlyOnce() {
        let counter = Counter()
        let catalog = RemoteCatalog(fetch: { counter.value += 1; throw TransportError(code: 503) })
        XCTAssertThrowsError(try catalog.load()) {
            XCTAssertEqual($0 as? TransportError, TransportError(code: 503))
        }
        XCTAssertEqual(counter.value, 1, "no retries")
    }

    func testRemoteMalformedPayloadThrowsDecodingError() {
        let catalog = RemoteCatalog(fetch: { Data("<html>oops</html>".utf8) })
        XCTAssertThrowsError(try catalog.load()) {
            XCTAssertTrue($0 is DecodingError, "expected DecodingError, got \($0)")
        }
    }

    func testRemoteCanRecoverAfterFailure() throws {
        let counter = Counter()
        let json = twoProducts
        let catalog = RemoteCatalog(fetch: {
            counter.value += 1
            if counter.value == 1 { throw TransportError(code: 1) }
            return Data(json.utf8)
        })
        XCTAssertThrowsError(try catalog.load())
        XCTAssertEqual(try catalog.load().count, 2)
        XCTAssertEqual(counter.value, 2)
    }
}
