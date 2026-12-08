//
//  InstructionSet.swift
//  FAC_Common
//
//  CPU-agnostic decoding (FAK-68 / DIS-14): the disassembler asks an
//  InstructionSet what one instruction at an address is; adding a CPU means
//  adding a conformance, nothing else.
//

import Foundation

/// One decoded instruction, in the shape a disassembler needs.
public struct DecodedInstruction: Sendable, Equatable {
    /// How control leaves the instruction, so a walker knows whether the next
    /// address is reachable and which addresses to queue.
    public enum Flow: Sendable, Equatable {
        case normal     // falls through
        case branch     // conditional: target and fall-through
        case jump       // unconditional: target only
        case call       // target and fall-through
        case stop       // return/interrupt: neither
    }

    /// The full text, e.g. `LD A,$1234` or `STA $900F`.
    public let mnemonic: String
    public let length: Int
    public let flow: Flow
    /// Absolute addresses this instruction transfers to.
    public let targets: [Address]

    public init(mnemonic: String, length: Int, flow: Flow = .normal, targets: [Address] = []) {
        self.mnemonic = mnemonic
        self.length = length
        self.flow = flow
        self.targets = targets
    }
}

/// A CPU's decoder.
public protocol InstructionSet: Sendable {
    /// Stable id, e.g. `"z80"`, `"mos6502"`.
    var id: String { get }
    /// The address shape this CPU's memory lives in.
    var space: AddressSpace { get }
    /// Decodes the instruction starting at the slice's first byte. Returns nil
    /// for an illegal opcode or when the slice is too short to hold it.
    func decode(_ bytes: ArraySlice<UInt8>, at address: Address) -> DecodedInstruction?
}
