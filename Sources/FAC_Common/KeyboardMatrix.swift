//
//  KeyboardMatrix.swift
//  FAC_Common
//
//  One host-key → matrix-cell mapping shared by every machine (FAK-38 / LIB-05).
//

import Foundation

/// A machine's keyboard matrix: which host key code presses which cell, and how
/// long a short tap is held.
///
/// A cell is a row selector and a bit within it. Both machines scan by writing
/// an active-low selector (one zero bit) to a port and reading the bits back:
/// the Spectrum's half-rows are ports 0xFE/0xFD/…/0x7F, the VIC-20's are the
/// VIA column bytes of the same shape. A key that needs two cells — CAPS SHIFT
/// and 5 for cursor-left — maps to both, which is how shifted keys are
/// expressed; nothing in the machine needs to know about shift.
public struct KeyboardMatrix: Sendable, Equatable {

    public struct Cell: Hashable, Sendable {
        public let selector: UInt8
        public let bit: UInt8

        public init(_ selector: UInt8, _ bit: UInt8) {
            self.selector = selector
            self.bit = bit
        }
    }

    /// Host key code → the cells that key presses.
    public let keys: [Int: [Cell]]

    /// A host tap shorter than this many emulated frames is held for this many.
    /// Games sample the keyboard once per frame, so a one-frame tap can land
    /// between two polls and be lost.
    public let minimumFrames: Int

    public init(_ keys: [Int: [Cell]], minimumFrames: Int = 3) {
        self.keys = keys
        self.minimumFrames = minimumFrames
    }

    /// The cells for a host key; empty for keys this machine does not map.
    public func cells(for key: Int) -> [Cell] {
        keys[key] ?? []
    }
}
