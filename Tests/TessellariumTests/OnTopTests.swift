import CoreGraphics
import XCTest
@testable import Tessellarium

final class OnTopTests: XCTestCase {
    func testToggleSwitchesAndUnpins() {
        var list = PinList<UInt32>()
        XCTAssertEqual(list.toggle(7, mode: .raise), .raise)
        XCTAssertEqual(list.toggle(7, mode: .preview), .preview, "the other shortcut switches mode")
        XCTAssertNil(list.toggle(7, mode: .preview), "the same shortcut again unpins")
        XCTAssertTrue(list.isEmpty)
    }

    func testRaiseOrderKeepsOldestFirstAndSkipsPreviews() {
        var list = PinList<UInt32>()
        list.toggle(1, mode: .raise)
        list.toggle(2, mode: .preview)
        list.toggle(3, mode: .raise)
        XCTAssertEqual(list.raiseOrder, [1, 3])
    }

    func testPruneDropsClosedWindows() {
        var list = PinList<UInt32>()
        list.toggle(1, mode: .raise)
        list.toggle(2, mode: .raise)
        let dead = list.prune { $0 != 1 }
        XCTAssertEqual(dead, [1])
        XCTAssertEqual(list.raiseOrder, [2])
    }

    func testPreviewSizeKeepsAspectAndNeverGrows() {
        let wide = PinGeometry.previewSize(for: CGSize(width: 1920, height: 1080), max: CGSize(width: 480, height: 360))
        XCTAssertEqual(wide, CGSize(width: 480, height: 270))
        let tall = PinGeometry.previewSize(for: CGSize(width: 600, height: 1200), max: CGSize(width: 480, height: 360))
        XCTAssertEqual(tall, CGSize(width: 180, height: 360))
        let small = PinGeometry.previewSize(for: CGSize(width: 200, height: 100), max: CGSize(width: 480, height: 360))
        XCTAssertEqual(small, CGSize(width: 200, height: 100))
    }

    func testBorderSurroundsTheWindow() {
        let window = CGRect(x: 100, y: 100, width: 800, height: 600)
        let border = PinGeometry.borderFrame(around: window, width: 4)
        XCTAssertTrue(border.contains(window))
        XCTAssertEqual(border.width, 808)
    }

    func testSettingsDefaultsAndRoundTrip() throws {
        let old = try JSONDecoder().decode(AppSettings.self, from: Data(#"{"onTop":{"showBorder":false}}"#.utf8))
        XCTAssertFalse(old.onTop.showBorder)
        XCTAssertTrue(old.onTop.hotkeysEnabled)
        var s = AppSettings()
        s.onTop.borderWidth = 7
        XCTAssertEqual(try JSONDecoder().decode(AppSettings.self, from: JSONEncoder().encode(s)).onTop, s.onTop)
    }
}
