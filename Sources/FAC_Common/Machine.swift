//
//  Machine.swift
//  FAC_Common
//
//  The lifecycle a machine implements for its CPU (LIB-02).
//

import Foundation

/// What every CPU needs from the machine it runs in: the per-frame and
/// per-instruction hooks that used to be `open` members on the CPU itself.
/// A machine keeps its display, sound and input; the CPU calls back here.
public protocol Machine: AnyObject {
    var tStatesPerScanline: Int { get }
    var frameTStates: Int { get }
    var videoFrameTStates: Int { get }
    var interruptStartTState: Int { get }
    var interruptEndTState: Int { get }

    func frameWillStart()
    func postInstruction(t: Int)
    func scanlineCrossed(line: Int)
    func preProcess() async
    func postProcess() async
    func display() async
    func reset() async
}

public extension Machine {
    var tStatesPerScanline: Int { 224 }
    var videoFrameTStates: Int { frameTStates }
    var interruptStartTState: Int { 0 }
    var interruptEndTState: Int { 32 }
    func frameWillStart() {}
    func postInstruction(t: Int) {}
    func scanlineCrossed(line: Int) {}
    func preProcess() async {}
    func postProcess() async {}
    func display() async {}
    func reset() async {}
}

/// The hardware a Z80 machine provides: port I/O and the fetch hooks its
/// peripherals trap. A machine that does not consume an access falls through
/// to the CPU's `…Direct` implementation.
public protocol Z80Machine: Machine {
    func readPort(lower: UInt8, upper: UInt8) -> UInt8
    func writePort(lower: UInt8, upper: UInt8?, value: UInt8)
    func nextRegWrite(_ reg: UInt8, value: UInt8)
    /// Return true when the hook handled the fetch itself.
    func preFetch(pc: UInt16) -> Bool
    func postFetch(pc: UInt16)
    func preInPerform()
}

public extension Z80Machine {
    func nextRegWrite(_ reg: UInt8, value: UInt8) {}
    func preFetch(pc: UInt16) -> Bool { false }
    func postFetch(pc: UInt16) {}
    func preInPerform() {}
}

/// The hardware a 6502 machine provides: its memory map and the interrupt
/// line. A machine that does not consume a read or write falls through to the
/// CPU's own RAM.
public protocol M6502Machine: Machine {
    func memoryRead(from address: UInt16) async -> UInt8
    func memoryWrite(to address: UInt16, value: UInt8) async
    func handleInterupt() async
}
