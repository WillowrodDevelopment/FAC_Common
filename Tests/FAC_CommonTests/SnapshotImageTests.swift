import XCTest
@testable import FAC_Common

final class SnapshotImageTests: XCTestCase {

    func test48KIsOneFlatBank() throws {
        let image = try SnapshotImage(
            machine: "spectrum48k",
            space: .spectrum48K,
            banks: [[UInt8](repeating: 0, count: 0x10000)]
        )
        XCTAssertEqual(image.banks.count, 1)
        XCTAssertTrue(image.space.isFlat)
        XCTAssertEqual(image.flatByte(at: 0x6800), 0)
    }

    func test128KCarriesEightRamAndTwoRomBanks() throws {
        let banks = Array(repeating: [UInt8](repeating: 0, count: 0x4000), count: 10)
        let image = try SnapshotImage(
            machine: "spectrum128k",
            space: .spectrum128K,
            banks: banks,
            paging: [0x4000: 5, 0x8000: 2, 0xC000: 0],
            pc: 0x8000
        )
        XCTAssertEqual(image.banks.count, 10)
        XCTAssertEqual(image.bank(atWindow: 0xC000), 0)
        XCTAssertEqual(image.bank(atWindow: 0x4000), 5)
        XCTAssertNil(image.bank(atWindow: 0x0000), "ROM window was not banked at snapshot time")
        XCTAssertNil(image.flatByte(at: 0), "a banked image has no flat read")
    }

    func testBankSizesAreValidated() {
        XCTAssertThrowsError(try SnapshotImage(
            machine: "spectrum128k",
            space: .spectrum128K,
            banks: [[UInt8](repeating: 0, count: 0x1000)]
        )) { error in
            XCTAssertEqual(error as? SnapshotImage.SnapshotError,
                           .bankSizeMismatch(bank: 0, expected: 0x4000, got: 0x1000))
        }
    }

    func testTooManyBanksAndBadPagingAreRejected() {
        XCTAssertThrowsError(try SnapshotImage(
            machine: "spectrum48k",
            space: .spectrum48K,
            banks: [[UInt8](repeating: 0, count: 0x10000), [UInt8](repeating: 0, count: 0x10000)]
        )) { error in
            XCTAssertEqual(error as? SnapshotImage.SnapshotError,
                           .tooManyBanks(expected: 1, got: 2))
        }

        XCTAssertThrowsError(try SnapshotImage(
            machine: "spectrum128k",
            space: .spectrum128K,
            banks: [[UInt8](repeating: 0, count: 0x4000)],
            paging: [0xC010: 0]
        )) { error in
            XCTAssertEqual(error as? SnapshotImage.SnapshotError, .windowNotAligned(0xC010))
        }
    }
}
