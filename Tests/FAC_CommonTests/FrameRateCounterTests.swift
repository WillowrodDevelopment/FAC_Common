import XCTest
@testable import FAC_Common

final class FrameRateCounterTests: XCTestCase {

    /// Runs a machine at `fps` for `seconds`, advancing an exact millisecond
    /// clock (50 and 100 fps divide 1000 cleanly, so boundaries land on whole
    /// seconds and the arithmetic cannot drift).
    private func run(_ counter: inout FrameRateCounter, ms: inout Int, fps: Int, seconds: Int) {
        for _ in 0..<(fps * seconds) {
            ms += 1000 / fps
            counter.tick(now: Double(ms) / 1000.0)
        }
    }

    func testNothingIsPublishedBeforeTheFirstSecond() {
        var counter = FrameRateCounter(now: 0)
        var ms = 0
        for _ in 0..<49 {
            ms += 20
            XCTAssertNil(counter.tick(now: Double(ms) / 1000.0), "not a whole second yet")
        }
        XCTAssertEqual(counter.value, 0)
    }

    func testSteadyRateReportsExactlyThatRate() {
        var slow = FrameRateCounter(now: 0)
        var ms = 0
        run(&slow, ms: &ms, fps: 50, seconds: 3)
        XCTAssertEqual(slow.value, 50)

        var fast = FrameRateCounter(now: 0)
        var ms2 = 0
        run(&fast, ms: &ms2, fps: 100, seconds: 3)
        XCTAssertEqual(fast.value, 100)
    }

    func testWindowEvictsOldSeconds() {
        var counter = FrameRateCounter(windowSeconds: 2, now: 0)
        var ms = 0
        run(&counter, ms: &ms, fps: 50, seconds: 3)
        XCTAssertEqual(counter.value, 50)

        run(&counter, ms: &ms, fps: 100, seconds: 3)
        XCTAssertEqual(counter.value, 100, "both seconds in the window are at the new rate")
    }

    func testAChangeIsAveragedBeforeItIsAbsorbed() {
        var counter = FrameRateCounter(windowSeconds: 10, now: 0)
        var ms = 0
        run(&counter, ms: &ms, fps: 50, seconds: 1)
        run(&counter, ms: &ms, fps: 100, seconds: 1)
        XCTAssertEqual(counter.value, 75, "mean of one 50 fps second and one 100 fps second")
    }

    func testResetClearsTheWindow() {
        var counter = FrameRateCounter(now: 0)
        var ms = 0
        run(&counter, ms: &ms, fps: 50, seconds: 2)
        XCTAssertEqual(counter.value, 50)

        counter.reset(now: Double(ms) / 1000.0)
        XCTAssertEqual(counter.value, 0)

        run(&counter, ms: &ms, fps: 50, seconds: 2)
        XCTAssertEqual(counter.value, 50, "after a reset the average starts again")
    }
}
