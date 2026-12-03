//
//  FrameRateCounter.swift
//  FAC_Common
//
//  One fps counter for every emulated CPU. The Z80 and 6502 cores each had
//  their own copy of this logic, which meant the window maths had to be edited
//  twice and could drift (FAK-36 / LIB-04).
//

import Foundation

/// A rolling frame-rate average.
///
/// The value is the mean of the last `windowSeconds` completed seconds, so it
/// settles instead of reporting whichever partial second a frame landed in.
/// `tick` does nothing but count until a whole second has elapsed, so calling
/// it once per emulated frame is cheap. Time is injectable, which keeps the
/// arithmetic testable without waiting.
public struct FrameRateCounter: Sendable {
    /// The current average, in frames per second. 0 until the first second has
    /// completed.
    public private(set) var value: Int = 0

    /// How many seconds the average covers.
    public let windowSeconds: Int

    private var frames = 0
    private var completedSeconds: [Int] = []
    private var secondStart: TimeInterval

    public init(windowSeconds: Int = 10, now: TimeInterval = Date().timeIntervalSince1970) {
        self.windowSeconds = max(1, windowSeconds)
        self.secondStart = now
    }

    /// Records one frame. Returns the new average when a whole second has
    /// completed, or nil when there is nothing new to publish yet.
    @discardableResult
    public mutating func tick(now: TimeInterval = Date().timeIntervalSince1970) -> Int? {
        // Close the previous second *before* counting this frame, so the frame
        // that crosses the boundary belongs to the new second and a steady
        // 50 Hz machine reports exactly 50, not 51.
        var published: Int?
        if now - secondStart >= 1 {
            completedSeconds.append(frames)
            if completedSeconds.count > windowSeconds {
                completedSeconds.removeFirst(completedSeconds.count - windowSeconds)
            }
            frames = 0
            secondStart = now
            let total = completedSeconds.reduce(0, +)
            value = Int((Double(total) / Double(completedSeconds.count)).rounded())
            published = value
        }
        frames += 1
        return published
    }

    /// Clears the window. Call when the machine is paused so a resumed
    /// machine does not report an average from before the pause.
    public mutating func reset(now: TimeInterval = Date().timeIntervalSince1970) {
        frames = 0
        completedSeconds.removeAll()
        secondStart = now
        value = 0
    }
}
