import CoreGraphics
import XCTest
@testable import Tessellarium

final class MouseUtilitiesTests: XCTestCase {
    // MARK: Double ⌃

    private func tap(_ d: inout DoubleTapDetector, at t: TimeInterval, hold: TimeInterval = 0.08) -> Bool {
        _ = d.modifierChanged(watchedAlone: true, allReleased: false, time: t)
        return d.modifierChanged(watchedAlone: false, allReleased: true, time: t + hold)
    }

    func testTwoQuickTapsFire() {
        var d = DoubleTapDetector()
        XCTAssertFalse(tap(&d, at: 0))
        XCTAssertTrue(tap(&d, at: 0.25))
        // A third tap starts a new pair.
        XCTAssertFalse(tap(&d, at: 0.5))
    }

    func testSlowTapsOrLongHoldsDoNotFire() {
        var d = DoubleTapDetector()
        XCTAssertFalse(tap(&d, at: 0))
        XCTAssertFalse(tap(&d, at: 1.5))
        var held = DoubleTapDetector()
        XCTAssertFalse(tap(&held, at: 0, hold: 0.8))
        XCTAssertFalse(tap(&held, at: 1.0, hold: 0.8))
    }

    func testShortcutsInBetweenDoNotFire() {
        // ⌃C, ⌃C must not look like ⌃ ⌃.
        var d = DoubleTapDetector()
        _ = d.modifierChanged(watchedAlone: true, allReleased: false, time: 0)
        d.otherInput()
        XCTAssertFalse(d.modifierChanged(watchedAlone: false, allReleased: true, time: 0.1))
        _ = d.modifierChanged(watchedAlone: true, allReleased: false, time: 0.2)
        d.otherInput()
        XCTAssertFalse(d.modifierChanged(watchedAlone: false, allReleased: true, time: 0.3))

        // ⌃ then ⌃⇧ breaks the sequence too.
        var e = DoubleTapDetector()
        XCTAssertFalse(tap(&e, at: 0))
        _ = e.modifierChanged(watchedAlone: true, allReleased: false, time: 0.2)
        _ = e.modifierChanged(watchedAlone: false, allReleased: false, time: 0.22)
        XCTAssertFalse(e.modifierChanged(watchedAlone: false, allReleased: true, time: 0.3))
    }

    // MARK: Shake

    func testShakeFiresOnFastBackAndForth() {
        var s = ShakeDetector()
        var fired = false
        var t: TimeInterval = 0
        for i in 0..<12 {
            for _ in 0..<4 {
                t += 0.01
                fired = s.moved(dx: i.isMultiple(of: 2) ? 20 : -20, time: t) || fired
            }
        }
        XCTAssertTrue(fired)
    }

    func testNormalMovementIsNotAShake() {
        var s = ShakeDetector()
        var fired = false
        var t: TimeInterval = 0
        // A long move right, a little wobble, a long move left, slowly.
        for _ in 0..<50 { t += 0.016; fired = s.moved(dx: 8, time: t) || fired }
        for dx in [-2.0, 3, -1, 2] { t += 0.016; fired = s.moved(dx: dx, time: t) || fired }
        for _ in 0..<50 { t += 0.016; fired = s.moved(dx: -8, time: t) || fired }
        XCTAssertFalse(fired)
    }

    // MARK: Crosshairs

    func testCrosshairSegmentsLeaveAGap() {
        let rect = CGRect(x: 0, y: 0, width: 1000, height: 500)
        let segs = CrosshairGeometry.segments(in: rect, cursor: CGPoint(x: 400, y: 200), gap: 20)
        XCTAssertEqual(segs.count, 4)
        XCTAssertEqual(segs[0].1.x, 380)
        XCTAssertEqual(segs[1].0.x, 420)
        XCTAssertEqual(segs[2].1.y, 180)
        XCTAssertEqual(segs[3].0.y, 220)
    }

    func testCrosshairsOnAnotherScreen() {
        // Cursor on a screen to the right at the same height: only the horizontal line shows here.
        let rect = CGRect(x: 0, y: 0, width: 1000, height: 500)
        let segs = CrosshairGeometry.segments(in: rect, cursor: CGPoint(x: 1500, y: 200), gap: 20)
        XCTAssertEqual(segs.count, 1)
        XCTAssertEqual(segs[0].0.x, 0)
        XCTAssertEqual(segs[0].1.x, 1000)
        // Cursor on a screen above and to the right: nothing here.
        XCTAssertTrue(CrosshairGeometry.segments(in: rect, cursor: CGPoint(x: 1500, y: 900), gap: 20).isEmpty)
    }

    func testCursorAtTheEdge() {
        let rect = CGRect(x: 0, y: 0, width: 1000, height: 500)
        let segs = CrosshairGeometry.segments(in: rect, cursor: CGPoint(x: 0, y: 0), gap: 10)
        XCTAssertEqual(segs.count, 2) // only right and up
    }

    // MARK: Settings

    func testSettingsRoundTripAndDefaults() throws {
        var settings = AppSettings()
        settings.mouse.crosshairsOn = true
        settings.mouse.crosshairColor = RGBAColor(red: 0.1, green: 0.2, blue: 0.3, alpha: 0.4)
        let back = try JSONDecoder().decode(AppSettings.self, from: JSONEncoder().encode(settings))
        XCTAssertEqual(back.mouse, settings.mouse)

        let old = try JSONDecoder().decode(AppSettings.self, from: Data(#"{"mouse":{"crosshairsOn":true}}"#.utf8))
        XCTAssertTrue(old.mouse.crosshairsOn)
        XCTAssertEqual(old.mouse.findActivation, .doubleControl)
        XCTAssertFalse(old.mouse.highlighterOn)
    }
}
