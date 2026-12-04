//
//  CPU.swift
//  FAC_Common
//
//  The machine-facing CPU surface shared by every core (XCM-01).
//

import Foundation

/// A memory bus a CPU can read and write. Cores keep their own concrete
/// memory types; this is the boundary a machine composes a CPU against.
public protocol CPUBus: AnyObject {
    func read(at address: UInt16) -> UInt8
    func write(_ value: UInt8, at address: UInt16)
}

/// The control surface every CPU exposes to its machine: one instruction at a
/// time, reset, and the two interrupt lines. Flags and opcode tables stay with
/// the core - they are not shared between a Z80 and a 6502.
public protocol CPU: AnyObject {
    /// The memory this CPU was built with. Machines inject the bus through the
    /// CPU's initialiser, so there is exactly one.
    var bus: CPUBus { get }

    var programCounter: UInt16 { get set }

    /// The core's own reset sequence. A machine that also needs a reset vector
    /// (the 6502's 0xFFFC) does that in its own reset.
    func reset() async

    /// Execute one instruction and return the cycles it consumed.
    @discardableResult
    func executeInstruction() async -> Int

    /// Assert a maskable interrupt request.
    func assertIRQ()

    /// Assert a non-maskable interrupt request.
    func assertNMI()
}

extension RAM: CPUBus {
    public func read(at address: UInt16) -> UInt8 { peek(location: address) }
    public func write(_ value: UInt8, at address: UInt16) { poke(location: address, value: value) }
}
