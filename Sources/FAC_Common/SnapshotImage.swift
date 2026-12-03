//
//  SnapshotImage.swift
//  FAC_Common
//
//  A machine-agnostic snapshot: banks, the paging map observed at snapshot
//  time, and the registers needed to resume. Replaces "a flat 64K array" as the
//  disassembler's input (FAK-40 / LIB-09).
//

import Foundation

/// A loaded snapshot, whatever the machine.
///
/// `banks` is indexed by bank number and every bank must be exactly
/// `space.pageSize` bytes. `paging` maps a 64K window start (e.g. `0xC000`) to
/// the bank visible there when the snapshot was taken — the disassembler uses it
/// to know what the program could actually see, without pretending that is the
/// only mapping that ever occurred.
public struct SnapshotImage: Sendable, Equatable {
    public let machine: String
    public let space: AddressSpace
    public let banks: [[UInt8]]
    public let paging: [Int: Int]
    public let pc: UInt16
    public let sp: UInt16

    public enum SnapshotError: Error, Equatable {
        case bankSizeMismatch(bank: Int, expected: Int, got: Int)
        case tooManyBanks(expected: Int, got: Int)
        case bankOutOfRange(Int)
        case windowNotAligned(Int)
    }

    public init(
        machine: String,
        space: AddressSpace,
        banks: [[UInt8]],
        paging: [Int: Int] = [:],
        pc: UInt16 = 0,
        sp: UInt16 = 0
    ) throws {
        guard banks.count <= space.bankCount else {
            throw SnapshotError.tooManyBanks(expected: space.bankCount, got: banks.count)
        }
        for (index, bank) in banks.enumerated() where bank.count != space.pageSize {
            throw SnapshotError.bankSizeMismatch(bank: index, expected: space.pageSize, got: bank.count)
        }
        for (window, bank) in paging {
            guard window % space.pageSize == 0 else { throw SnapshotError.windowNotAligned(window) }
            guard (0..<max(banks.count, 1)).contains(bank) else { throw SnapshotError.bankOutOfRange(bank) }
        }
        self.machine = machine
        self.space = space
        self.banks = banks
        self.paging = paging
        self.pc = pc
        self.sp = sp
    }

    /// The bank visible at a 64K window start, or nil when the snapshot did not
    /// record one.
    public func bank(atWindow window: Int) -> Int? { paging[window] }

    /// Reads a byte from a flat snapshot (no banking). Banked reads go through
    /// `bank(atWindow:)` and `banks[...]` so the caller is explicit about which
    /// bank it meant.
    public func flatByte(at offset: UInt16) -> UInt8? {
        guard space.isFlat, let bank = banks.first, Int(offset) < bank.count else { return nil }
        return bank[Int(offset)]
    }
}
