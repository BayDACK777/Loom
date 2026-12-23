import XCTest
@testable import LoomCompiler
@testable import LoomCore

final class MediaClockPortableTests: XCTestCase {
    func testMediaClockReturnsMonotonicUptimeInSeconds() throws {
        let source = """
        import time
        state stamp = nil
        on run { stamp = time.media() }
        Text("")
        """
        let document = try LoomCompiler.compile(source, trust: .app)
        let runtime = LoomRuntime(document: document, libraries: .standard, trust: .app)
        var previous = 0.0
        for _ in 0..<32 {
            let before = Double(LoomTraceClock.uptimeNanoseconds()) / 1_000_000_000
            XCTAssertTrue(runtime.handle("run"))
            let value = try XCTUnwrap(runtime.value(of: "stamp")?.asDouble)
            let after = Double(LoomTraceClock.uptimeNanoseconds()) / 1_000_000_000
            XCTAssertGreaterThanOrEqual(value, before - 0.000001)
            XCTAssertLessThanOrEqual(value, after + 0.000001)
            XCTAssertGreaterThanOrEqual(value, previous)
            previous = value
        }
    }

    func testMediaClockRemainsAppOnly() {
        XCTAssertThrowsError(try LoomCompiler.compile("import time\nText(str(time.media()))", trust: .user))
    }
}
