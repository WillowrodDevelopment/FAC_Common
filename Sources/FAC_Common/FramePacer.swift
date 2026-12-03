//
//  FramePacer.swift
//  FAC_Common
//
//  Deadline-based frame pacing for the emulation loops.
//
//  The old code slept until the next frame, then reset its reference point to
//  the *actual* wake time. Every overshoot in `Task.sleep` was therefore added
//  to the next frame, so a 50 Hz machine drifted to ~48 Hz and stayed there
//  (a steady 0.8 ms late wake at 20 ms is 4%). This keeps an absolute deadline
//  and advances it by the period, so overshoot is absorbed by the next, shorter
//  sleep instead of accumulating.
//

import Foundation

public struct FramePacer: Sendable {
    /// Target seconds per frame.
    public private(set) var period: TimeInterval
    /// When the next frame is due.
    private var deadline: TimeInterval

    public init(period: TimeInterval, now: TimeInterval) {
        self.period = max(0, period)
        self.deadline = now + self.period
    }

    /// Changes the target rate. Rebases the deadline so a speed switch does not
    /// cause a burst of catch-up frames.
    public mutating func setPeriod(_ newPeriod: TimeInterval, now: TimeInterval) {
        let clamped = max(0, newPeriod)
        guard clamped != period else { return }
        period = clamped
        deadline = now + clamped
    }

    /// Re-bases the schedule after a pause, a background stretch or a stall.
    public mutating func reset(now: TimeInterval) {
        deadline = now + period
    }

    /// Seconds to sleep before the next frame. The deadline advances by exactly
    /// one period (from the deadline, not from `now`), so a late wake-up is
    /// compensated by the following, shorter sleep instead of being added to
    /// every frame. Returns 0 when the next frame is already due.
    public mutating func nextSleep(now: TimeInterval) -> TimeInterval {
        let sleep = max(0, deadline - now)
        deadline += period
        // So far behind that catching up would burst (a pause, a suspend, a
        // very slow frame): resync rather than run a run of zero-sleep frames.
        if now - deadline >= period {
            deadline = now + period
        }
        return sleep
    }
}
