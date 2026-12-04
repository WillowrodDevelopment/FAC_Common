import XCTest
@testable import FAC_Common

final class AddressTests: XCTestCase {

    func testFlatSpaceAddressesNeedNoBank() throws {
        let space = AddressSpace.spectrum48K
        XCTAssertTrue(space.isFlat)
        let a = try space.address(bank: nil, offset: 0x6800)
        XCTAssertEqual(a.bank, nil)
        XCTAssertEqual(a.description, "6800")
    }

    func testFlatSpaceRejectsABank() {
        XCTAssertThrowsError(try AddressSpace.spectrum48K.address(bank: 2, offset: 0)) {
            XCTAssertEqual($0 as? AddressSpace.AddressError, .bankNotAllowedForFlatSpace)
        }
    }

    func testBankedSpaceValidatesBankAndOffset() throws {
        let space = AddressSpace.spectrum128K
        XCTAssertFalse(space.isFlat)
        XCTAssertEqual(try space.address(bank: 9, offset: 0x3FFF).bank, 9)
        XCTAssertThrowsError(try space.address(bank: 10, offset: 0)) {
            XCTAssertEqual($0 as? AddressSpace.AddressError, .bankOutOfRange(10))
        }
        XCTAssertThrowsError(try space.address(bank: 1, offset: 0x4000)) {
            XCTAssertEqual($0 as? AddressSpace.AddressError, .offsetOutOfRange(0x4000))
        }
        XCTAssertThrowsError(try space.address(bank: nil, offset: 0)) {
            XCTAssertEqual($0 as? AddressSpace.AddressError, .bankOutOfRange(-1))
        }
    }

    func testTheSameOffsetInDifferentBanksIsNotEqual() throws {
        let space = AddressSpace.spectrum128K
        let bank2 = try space.address(bank: 2, offset: 0x0800)
        let bank5 = try space.address(bank: 5, offset: 0x0800)
        XCTAssertNotEqual(bank2, bank5)
        XCTAssertEqual(bank2.description, "2:0800")
        XCTAssertEqual(Set([bank2, bank5, bank2]).count, 2)
    }

    func testAddressesFromDifferentMachinesNeverCollide() throws {
        let spectrum = try AddressSpace.spectrum128K.address(bank: 0, offset: 0)
        let vic = try AddressSpace.flat("vic20").address(bank: nil, offset: 0)
        XCTAssertNotEqual(spectrum, vic)
        XCTAssertEqual(spectrum.space, "spectrum128k")
        XCTAssertEqual(vic.space, "vic20")
    }

    func testAddressSpaceRoundTripsThroughJSON() throws {
        let data = try JSONEncoder().encode(AddressSpace.spectrum128K)
        XCTAssertEqual(try JSONDecoder().decode(AddressSpace.self, from: data), .spectrum128K)

        let flat = try JSONEncoder().encode(AddressSpace.flat("vic20"))
        XCTAssertEqual(try JSONDecoder().decode(AddressSpace.self, from: flat), .flat("vic20"))
    }

    func testOrderingIsSpaceThenBankThenOffset() throws {
        let s = AddressSpace.spectrum128K
        let otherSpace = Address(space: "aaa", offset: 0)
        let b0 = try s.address(bank: 0, offset: 0x3FFF)
        let b1 = try s.address(bank: 1, offset: 0)
        let b1later = try s.address(bank: 1, offset: 0x10)
        XCTAssertLessThan(otherSpace, b0, "different spaces sort by id")
        XCTAssertLessThan(b0, b1, "bank before offset")
        XCTAssertLessThan(b1, b1later)
        XCTAssertEqual([b1later, b0, b1, otherSpace].sorted(), [otherSpace, b0, b1, b1later])
    }
}
