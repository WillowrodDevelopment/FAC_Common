//
//  CoverageMap.swift
//  FAC_Common
//
//  Which addresses the program actually executed (FAK-58 / DIS-04).
//

import Foundation

/// Per-address execution coverage with provenance.
///
/// Keyed by `Address` rather than a flat 64K bitmap, so the same offset in two
/// banks is two marks (needed by DIS-12) and ROM pages keep their identity.
/// Recording is off unless a map is attached to the CPU, so the cost when off
/// is one nil check per instruction.
public final class CoverageMap: @unchecked Sendable {
    public enum Provenance: Int, Codable, Sendable, Comparable, CaseIterable {
        case runtime = 0
        case `static` = 1
        case user = 2

        public static func < (lhs: Provenance, rhs: Provenance) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }

    private let lock = NSLock()
    private var marks: [Address: Provenance] = [:]

    public init() {}

    /// Records `address` as covered. A stronger provenance is never downgraded,
    /// so a runtime hit cannot erase a user's mark.
    public func mark(_ address: Address, _ provenance: Provenance = .runtime) {
        lock.lock()
        defer { lock.unlock() }
        marks[address] = max(marks[address] ?? provenance, provenance)
    }

    public func provenance(at address: Address) -> Provenance? {
        lock.lock()
        defer { lock.unlock() }
        return marks[address]
    }

    public func isCovered(_ address: Address) -> Bool {
        provenance(at: address) != nil
    }

    public var count: Int {
        lock.lock()
        defer { lock.unlock() }
        return marks.count
    }

    public func removeAll() {
        lock.lock()
        defer { lock.unlock() }
        marks.removeAll()
    }

    /// Every mark in address order, for tests and export.
    public func allMarks() -> [(address: Address, provenance: Provenance)] {
        lock.lock()
        defer { lock.unlock() }
        return marks.sorted { $0.key < $1.key }.map { ($0.key, $0.value) }
    }

    /// How many addresses in one bank are covered (DIS-12).
    public func coveredCount(space: String, bank: Int?) -> Int {
        lock.lock()
        defer { lock.unlock() }
        return marks.keys.filter { $0.space == space && $0.bank == bank }.count
    }

    /// The first address in `space` that never executed, walking banks in
    /// address order and restarting after `after` when one is given (DIS-12).
    public func nextUnknown(in space: AddressSpace, after address: Address? = nil) -> Address? {
        lock.lock()
        let covered = Set(marks.keys)
        lock.unlock()

        let banks: [Int?] = space.isFlat ? [nil] : (0..<space.bankCount).map { Optional($0) }
        for bank in banks {
            for offset in 0..<space.pageSize {
                let candidate = Address(space: space.id, bank: bank, offset: UInt16(offset))
                if let address, candidate <= address { continue }
                if covered.contains(candidate) { continue }
                return candidate
            }
        }
        return nil
    }
}
