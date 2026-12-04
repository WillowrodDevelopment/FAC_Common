//
//  Address.swift
//  FAC_Common
//
//  A banked address and the address space it belongs to (FAK-37 / LIB-08).
//
//  The disassembler used a bare `Int` everywhere, which cannot express "this
//  label is at 0x8000 in bank 5, not the 0x8000 in bank 2". These types are the
//  starting point for the multi-bank work; the 48K case is the degenerate one
//  (one space, no bank) and must stay as easy to use as an Int.
//

import Foundation

/// A location in a machine's memory: a space, an optional bank, and an offset.
///
/// `bank == nil` means a flat space (the 48K Spectrum, a 6502's 64K). Ordering
/// is by space, then bank (flat first), then offset, so arrays of addresses
/// sort predictably across machines.
public struct Address: Hashable, Comparable, Sendable, Codable, CustomStringConvertible {
    /// Identifies the machine/address space, e.g. `"spectrum128k"`.
    public let space: String
    /// Page number, or `nil` for a flat space.
    public let bank: Int?
    public let offset: UInt16

    public init(space: String, bank: Int? = nil, offset: UInt16) {
        self.space = space
        self.bank = bank
        self.offset = offset
    }

    public static func < (lhs: Address, rhs: Address) -> Bool {
        if lhs.space != rhs.space { return lhs.space < rhs.space }
        let l = lhs.bank ?? -1
        let r = rhs.bank ?? -1
        if l != r { return l < r }
        return lhs.offset < rhs.offset
    }

    /// `6800` for a flat address, `3:8000` for a banked one.
    public var description: String {
        guard let bank else { return String(format: "%04X", offset) }
        return String(format: "%d:%04X", bank, offset)
    }
}

/// The shape of a machine's memory: page size, how many pages, and an id that
/// keeps addresses from different machines from colliding.
public struct AddressSpace: Sendable, Equatable, Codable {
    public let id: String
    /// Bytes per bank. A flat space uses 64K.
    public let pageSize: Int
    /// Number of distinct banks in the space (1 for a flat space).
    public let bankCount: Int

    public init(id: String, pageSize: Int, bankCount: Int) {
        precondition(pageSize > 0 && pageSize <= 0x10000, "page size must be 1...64K")
        precondition(bankCount > 0, "a space needs at least one bank")
        self.id = id
        self.pageSize = pageSize
        self.bankCount = bankCount
    }

    public enum AddressError: Error, Equatable {
        case bankOutOfRange(Int)
        case offsetOutOfRange(UInt16)
        case bankNotAllowedForFlatSpace
    }

    /// True when the space has no banking (48K Spectrum, 6502 machines).
    public var isFlat: Bool { bankCount == 1 && pageSize >= 0x10000 }

    /// Builds a validated address in this space.
    public func address(bank: Int?, offset: UInt16) throws -> Address {
        if isFlat {
            if let bank, bank != 0 { throw AddressError.bankNotAllowedForFlatSpace }
            return Address(space: id, bank: nil, offset: offset)
        }
        guard let bank else { throw AddressError.bankOutOfRange(-1) }
        guard (0..<bankCount).contains(bank) else { throw AddressError.bankOutOfRange(bank) }
        guard Int(offset) < pageSize else { throw AddressError.offsetOutOfRange(offset) }
        return Address(space: id, bank: bank, offset: offset)
    }

    // The machines this app knows about. Values match the hardware: 128K pages
    // are 16K (8 RAM + 2 ROM pages); the Next's MMU pages are 8K (256 of them).
    public static let spectrum48K = AddressSpace(id: "spectrum48k", pageSize: 0x10000, bankCount: 1)
    public static let spectrum128K = AddressSpace(id: "spectrum128k", pageSize: 0x4000, bankCount: 10)
    public static let spectrumNext = AddressSpace(id: "spectrumnext", pageSize: 0x2000, bankCount: 256)
    public static func flat(_ id: String) -> AddressSpace {
        AddressSpace(id: id, pageSize: 0x10000, bankCount: 1)
    }
}
