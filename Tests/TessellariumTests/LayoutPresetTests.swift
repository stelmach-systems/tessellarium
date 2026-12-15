import XCTest
@testable import Tessellarium

final class LayoutPresetTests: XCTestCase {
    func testScreenClassFromRealResolutions() {
        // Aspect ratios of visible frames (menu bar already subtracted where relevant).
        XCTAssertEqual(ScreenClass(aspect: 1512.0 / 949), .standard)     // MacBook Pro 14″
        XCTAssertEqual(ScreenClass(aspect: 2560.0 / 1415), .standard)    // 27″ 1440p
        XCTAssertEqual(ScreenClass(aspect: 1920.0 / 1200), .standard)    // 16:10
        XCTAssertEqual(ScreenClass(aspect: 1080.0 / 1895), .standard)    // portrait
        XCTAssertEqual(ScreenClass(aspect: 2560.0 / 1055), .ultrawide)   // 29–34″ 2560×1080
        XCTAssertEqual(ScreenClass(aspect: 3440.0 / 1415), .ultrawide)   // 34″ 3440×1440
        XCTAssertEqual(ScreenClass(aspect: 3840.0 / 1600), .ultrawide)   // 38″ 3840×1600
        XCTAssertEqual(ScreenClass(aspect: 5120.0 / 1415), .superUltrawide) // 49″ 5120×1440
        XCTAssertEqual(ScreenClass(aspect: 3840.0 / 1080), .superUltrawide) // 49″ 3840×1080
    }

    func testEveryPresetTilesTheScreen() {
        for preset in LayoutPresets.all {
            let layout = preset.makeLayout()
            let area = layout.zones.reduce(0.0) { $0 + $1.w * $1.h }
            XCTAssertEqual(area, 1, accuracy: 1e-9, preset.id)
            for zone in layout.zones {
                XCTAssertGreaterThan(zone.w, 0.05, preset.id)
                XCTAssertGreaterThan(zone.h, 0.05, preset.id)
                XCTAssertGreaterThanOrEqual(zone.x, 0, preset.id)
                XCTAssertGreaterThanOrEqual(zone.y, 0, preset.id)
                XCTAssertLessThanOrEqual(zone.x + zone.w, 1 + 1e-12, preset.id)
                XCTAssertLessThanOrEqual(zone.y + zone.h, 1 + 1e-12, preset.id)
            }
            // The right and bottom edges are hit exactly, so no sliver is left at the screen edge.
            XCTAssertEqual(layout.zones.map { $0.x + $0.w }.max() ?? 0, 1, accuracy: 1e-12, preset.id)
            XCTAssertEqual(layout.zones.map { $0.y + $0.h }.max() ?? 0, 1, accuracy: 1e-12, preset.id)
            XCTAssertEqual(Set(layout.zones.map(\.id)).count, layout.zones.count, preset.id)
        }
    }

    func testEveryScreenFamilyHasAGoodSelection() {
        XCTAssertEqual(Set(LayoutPresets.all.map(\.id)).count, LayoutPresets.all.count, "ids must be unique")
        for screen in ScreenClass.allCases {
            let presets = LayoutPresets.presets(for: screen)
            XCTAssertGreaterThanOrEqual(presets.count, 6, screen.rawValue)
            XCTAssertEqual(Set(presets.map(\.name)).count, presets.count, "names unique within \(screen)")
        }
    }

    func testNoZoneIsUnusablyNarrowOnItsScreen() {
        // A zone narrower than ~800 px is hard to use for a normal app window.
        for preset in LayoutPresets.all where preset.id != "std-portrait" {
            for zone in preset.makeLayout().zones {
                XCTAssertGreaterThanOrEqual(zone.w * preset.screen.referenceWidth, 800, preset.id)
            }
        }
    }

    func testPixelSummaryOn49Inch() {
        XCTAssertEqual(LayoutPresets.preset(id: "suw-focus")?.pixelSummary, "1280 · 2560 · 1280 px")
        XCTAssertEqual(LayoutPresets.preset(id: "suw-halves")?.pixelSummary, "2560 · 2560 px")
    }
}
