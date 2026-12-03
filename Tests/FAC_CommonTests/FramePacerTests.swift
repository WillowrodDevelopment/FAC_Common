import XCTest
@testable import FAC_Common

final class FramePacerTests: XCTestCase {

    func testASteadyMachineSleepsThePeriod() {
        var pacer = FramePacer(period: 0.02, now: 0)
        let sleep = pacer.nextSleep(now: 0)
        XCTAssertEqual(sleep, 0.02, accuracy: 1e-9)
    }

    /// The bug this type exists for: a late wake must not push the whole
    /// schedule back. Simulate `Task.sleep` always waking 0.8 ms late.
    func testLateWakeUpsDoNotAccumulateDrift() {
        var pacer = FramePacer(period: 0.02, now: 0)
        var now = 0.0
        let overshoot = 0.0008

        for _ in 0..<500 {
            let sleep = pacer.nextSleep(now: now)
            now += sleep + overshoot          // the sleep overshoots
            if sleep == 0 { now += overshoot }
        }

        // 500 frames at 20 ms should take 10 s; with the old scheme it would
        // take 10.4 s (48.1 fps). Allow one frame of slack.
        XCTAssertEqual(now, 10.0, accuracy: 0.021)
    }

    func testALongStallResyncsInsteadOfBursting() {
        var pacer = FramePacer(period: 0.02, now: 0)
        _ = pacer.nextSleep(now: 0)

        // The app was suspended for half a second.
        let afterStall = 0.5
        let sleep = pacer.nextSleep(now: afterStall)
        XCTAssertEqual(sleep, 0.0, "catch up immediately")
        let next = pacer.nextSleep(now: afterStall + 0.001)
        XCTAssertEqual(next, 0.019, accuracy: 1e-9, "then resume a normal period")
    }

    func testSpeedChangeRebasesTheDeadline() {
        var pacer = FramePacer(period: 0.02, now: 0)
        _ = pacer.nextSleep(now: 0)
        pacer.setPeriod(0.002, now: 0.01)
        XCTAssertEqual(pacer.nextSleep(now: 0.01), 0.002, accuracy: 1e-9)
        pacer.reset(now: 5)
        XCTAssertEqual(pacer.nextSleep(now: 5), 0.002, accuracy: 1e-9)
    }
}
