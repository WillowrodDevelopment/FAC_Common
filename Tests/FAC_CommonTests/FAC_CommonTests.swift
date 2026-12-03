import XCTest
@testable import FAC_Common

final class FAC_CommonTests: XCTestCase {
    /// Smoke test: the package's shared services exist and start from a clean
    /// slate. (The interesting behaviour lives in the focused test files.)
    func testLoggingServiceStartsWithNothingToReport() {
        let service = LoggingService()
        XCTAssertTrue(service.logcat.isEmpty)
        XCTAssertFalse(service.isLogging)
    }
}
