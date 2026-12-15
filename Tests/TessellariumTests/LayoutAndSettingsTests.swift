import XCTest
@testable import Tessellarium

final class LayoutTemplateTests: XCTestCase {
    private func assertTiles(_ layout: ZoneLayout, file: StaticString = #filePath, line: UInt = #line) {
        let area = layout.zones.reduce(0.0) { $0 + $1.w * $1.h }
        XCTAssertEqual(area, 1, accuracy: 0.0001, "\(layout.name) must cover the screen", file: file, line: line)
        for zone in layout.zones {
            XCTAssertGreaterThanOrEqual(zone.x, -0.0001, file: file, line: line)
            XCTAssertGreaterThanOrEqual(zone.y, -0.0001, file: file, line: line)
            XCTAssertLessThanOrEqual(zone.x + zone.w, 1.0001, file: file, line: line)
            XCTAssertLessThanOrEqual(zone.y + zone.h, 1.0001, file: file, line: line)
        }
        XCTAssertEqual(Set(layout.zones.map(\.id)).count, layout.zones.count, file: file, line: line)
    }

    func testAllTemplatesTileTheScreen() {
        for n in 1...10 { assertTiles(LayoutTemplates.columns(count: n)) }
        for n in 1...6 { assertTiles(LayoutTemplates.rows(count: n)) }
        for r in 1...6 { for c in 1...10 { assertTiles(LayoutTemplates.grid(rows: r, columns: c)) } }
        for c in stride(from: 0.25, through: 0.8, by: 0.05) {
            assertTiles(LayoutTemplates.focus(center: c))
            assertTiles(LayoutTemplates.sides(center: c))
        }
        LayoutTemplates.defaultLayouts().forEach { assertTiles($0) }
    }

    func testInvalidTemplateInputIsClamped() {
        XCTAssertEqual(LayoutTemplates.columns(count: 0).zones.count, 1)
        XCTAssertEqual(LayoutTemplates.grid(rows: -3, columns: 0).zones.count, 1)
        assertTiles(LayoutTemplates.focus(center: 5))
    }

    func testPolishNames() {
        Localization.language = .pl
        defer { Localization.language = .system }
        XCTAssertEqual(LayoutTemplates.columns(count: 1).name, "1 kolumna")
        XCTAssertEqual(LayoutTemplates.columns(count: 3).name, "3 kolumny")
        XCTAssertEqual(LayoutTemplates.columns(count: 5).name, "5 kolumn")
        XCTAssertEqual(LayoutTemplates.rows(count: 2).name, "2 wiersze")
        XCTAssertEqual(LayoutTemplates.rows(count: 6).name, "6 wierszy")
    }

    func testEnglishNames() {
        Localization.language = .en
        defer { Localization.language = .system }
        XCTAssertEqual(LayoutTemplates.columns(count: 1).name, "1 column")
        XCTAssertEqual(LayoutTemplates.columns(count: 4).name, "4 columns")
        XCTAssertEqual(LayoutTemplates.rows(count: 3).name, "3 rows")
        XCTAssertEqual(TemplateKind.focus.title, "Focus center")
    }

    func testLanguageSettingRoundTrips() throws {
        var settings = AppSettings()
        settings.language = .en
        let decoded = try JSONDecoder().decode(AppSettings.self, from: JSONEncoder().encode(settings))
        XCTAssertEqual(decoded.language, .en)
    }

    func testDuplicateGetsFreshIDs() {
        let original = LayoutTemplates.columns(count: 3)
        let copy = original.duplicated()
        XCTAssertNotEqual(copy.id, original.id)
        XCTAssertTrue(Set(copy.zones.map(\.id)).isDisjoint(with: original.zones.map(\.id)))
        XCTAssertEqual(copy.zones.map(\.w), original.zones.map(\.w))
    }
}

final class SnapperTests: XCTestCase {
    func testSnapsToNearbyEdge() {
        XCTAssertEqual(Snapper.snap(0.505, to: [0.5]), 0.5)
        XCTAssertEqual(Snapper.snap(0.333, to: []), 0.335, accuracy: 0.0001)
    }

    func testPositionStaysInsideScreen() {
        XCTAssertEqual(Snapper.snapPosition(-0.3, length: 0.4, candidates: [0, 1]), 0)
        XCTAssertEqual(Snapper.snapPosition(0.9, length: 0.4, candidates: [0, 1]), 0.6, accuracy: 0.0001)
        XCTAssertEqual(Snapper.snapPosition(0.3, length: 1.5, candidates: []), 0)
    }

    func testTrailingEdgeSnaps() {
        // Zone of width 0.3 whose right edge lands at 0.795 should snap to 0.8.
        XCTAssertEqual(Snapper.snapPosition(0.495, length: 0.3, candidates: [0, 1, 0.8]), 0.5, accuracy: 0.0001)
    }
}

final class SettingsCodingTests: XCTestCase {
    func testRoundTrip() throws {
        var settings = AppSettings()
        settings.enabledModules["zones"] = false
        settings.zones.dragModifier = .control
        settings.zones.screenLayouts["ABC"] = settings.zones.layouts[1].id
        let data = try JSONEncoder().encode(settings)
        let decoded = try JSONDecoder().decode(AppSettings.self, from: data)
        XCTAssertEqual(decoded.enabledModules["zones"], false)
        XCTAssertEqual(decoded.zones.dragModifier, .control)
        XCTAssertEqual(decoded.zones.layouts, settings.zones.layouts)
        XCTAssertEqual(decoded.zones.screenLayouts, settings.zones.screenLayouts)
    }

    func testOldOrPartialFilesFallBackToDefaults() throws {
        let decoded = try JSONDecoder().decode(AppSettings.self, from: Data(#"{"zones":{"showZoneNumbers":false}}"#.utf8))
        XCTAssertFalse(decoded.zones.showZoneNumbers)
        XCTAssertEqual(decoded.zones.dragModifier, .shift)
        XCTAssertFalse(decoded.zones.layouts.isEmpty)
    }

    func testCorruptZonesSectionDoesNotLoseEverything() throws {
        let decoded = try JSONDecoder().decode(AppSettings.self, from: Data(#"{"enabledModules":{"zones":true},"zones":{"layouts":"oops"}}"#.utf8))
        XCTAssertEqual(decoded.enabledModules["zones"], true)
        XCTAssertFalse(decoded.zones.layouts.isEmpty)
    }

    func testLayoutFallbacks() {
        var zs = ZonesSettings()
        let focus = zs.layouts.first { $0.kind == .focus }!
        XCTAssertEqual(zs.layout(forScreenID: "unknown", ultrawide: true).id, focus.id)
        XCTAssertEqual(zs.layout(forScreenID: "unknown", ultrawide: false).id, zs.layouts[0].id)
        zs.screenLayouts["s"] = UUID() // points at a deleted layout
        XCTAssertEqual(zs.layout(forScreenID: "s", ultrawide: false).id, zs.layouts[0].id)
    }
}
