import CoreGraphics
import XCTest
@testable import Tessellarium

final class ZoneGeometryTests: XCTestCase {
    let screen = CGRect(x: 0, y: 0, width: 5120, height: 1440) // 49" 32:9

    func testRectsRespectSpacingEverywhere() {
        let layout = LayoutTemplates.columns(count: 3)
        var spaced = layout
        spaced.spacing = 10
        let rects = ZoneGeometry.rects(for: spaced, in: screen)
        XCTAssertEqual(rects.count, 3)
        XCTAssertEqual(rects[0].minX, 10, accuracy: 1)
        XCTAssertEqual(rects[0].minY, 10, accuracy: 1)
        XCTAssertEqual(rects[2].maxX, 5110, accuracy: 1)
        XCTAssertEqual(rects[1].minX - rects[0].maxX, 10, accuracy: 1)
        XCTAssertEqual(rects[2].minX - rects[1].maxX, 10, accuracy: 1)
    }

    func testRectsWithoutSpacingTileTheScreen() {
        var layout = LayoutTemplates.grid(rows: 2, columns: 3)
        layout.spacing = 0
        let rects = ZoneGeometry.rects(for: layout, in: screen)
        let area = rects.reduce(CGFloat(0)) { $0 + $1.width * $1.height }
        XCTAssertEqual(area, screen.width * screen.height, accuracy: 5120 * 4)
        XCTAssertEqual(ZoneGeometry.union(rects), screen)
    }

    func testRectsHonourScreenOffset() {
        let second = CGRect(x: 5120, y: -200, width: 1728, height: 1117)
        var layout = LayoutTemplates.columns(count: 2)
        layout.spacing = 0
        let rects = ZoneGeometry.rects(for: layout, in: second)
        XCTAssertEqual(rects[0].minX, 5120)
        XCTAssertEqual(rects[0].minY, -200)
        XCTAssertEqual(rects[1].maxX, 5120 + 1728)
    }

    func testSelectionPicksContainingZone() {
        let rects = ZoneGeometry.rects(for: LayoutTemplates.columns(count: 4), in: screen)
        XCTAssertEqual(ZoneGeometry.selection(in: rects, point: CGPoint(x: 100, y: 700), anchor: nil, gapTolerance: 18), [0])
        XCTAssertEqual(ZoneGeometry.selection(in: rects, point: CGPoint(x: 5000, y: 700), anchor: nil, gapTolerance: 18), [3])
    }

    func testSelectionPrefersSmallestOverlappingZone() {
        let zones = [Zone(x: 0, y: 0, w: 1, h: 1), Zone(x: 0.4, y: 0.4, w: 0.2, h: 0.2)]
        let rects = ZoneGeometry.rects(zones: zones, spacing: 0, in: screen)
        XCTAssertEqual(ZoneGeometry.selection(in: rects, point: CGPoint(x: 2560, y: 720), anchor: nil, gapTolerance: 8), [1])
    }

    func testDropInGapSpansBothNeighbours() {
        var layout = LayoutTemplates.columns(count: 2)
        layout.spacing = 20
        let rects = ZoneGeometry.rects(for: layout, in: screen)
        let gapX = (rects[0].maxX + rects[1].minX) / 2
        XCTAssertEqual(Set(ZoneGeometry.selection(in: rects, point: CGPoint(x: gapX, y: 700), anchor: nil, gapTolerance: 28)), [0, 1])
    }

    func testAnchorSpansEveryTouchedZone() {
        let rects = ZoneGeometry.rects(for: LayoutTemplates.columns(count: 4), in: screen)
        let sel = ZoneGeometry.selection(in: rects, point: CGPoint(x: 3000, y: 700), anchor: CGPoint(x: 200, y: 700), gapTolerance: 18)
        XCTAssertEqual(Set(sel), [0, 1, 2])
    }

    func testOutsideEveryZoneSelectsNothing() {
        let zones = [Zone(x: 0, y: 0, w: 0.2, h: 0.2)]
        let rects = ZoneGeometry.rects(zones: zones, spacing: 0, in: screen)
        XCTAssertTrue(ZoneGeometry.selection(in: rects, point: CGPoint(x: 4000, y: 1200), anchor: nil, gapTolerance: 18).isEmpty)
    }

    func testEmptyLayoutIsSafe() {
        XCTAssertTrue(ZoneGeometry.rects(zones: [], spacing: 10, in: screen).isEmpty)
        XCTAssertNil(ZoneGeometry.union([]))
        XCTAssertTrue(ZoneGeometry.selection(in: [], point: .zero, anchor: .zero, gapTolerance: 10).isEmpty)
        XCTAssertTrue(ZoneGeometry.spatialOrder([]).isEmpty)
    }

    func testSpatialOrderIsLeftToRightThenTopToBottom() {
        var layout = LayoutTemplates.sides(center: 0.5)
        layout.zones.reverse()
        let rects = ZoneGeometry.rects(for: layout, in: screen)
        let ordered = ZoneGeometry.spatialOrder(rects).map { rects[$0] }
        for (a, b) in zip(ordered, ordered.dropFirst()) {
            XCTAssertTrue(a.minX < b.minX - 4 || (abs(a.minX - b.minX) <= 4 && a.minY < b.minY))
        }
    }

    func testCoveredPositionsForSpanningWindow() {
        let rects = ZoneGeometry.rects(for: LayoutTemplates.columns(count: 4), in: screen)
        let order = ZoneGeometry.spatialOrder(rects)
        let window = rects[1].union(rects[2])
        XCTAssertEqual(ZoneGeometry.coveredPositions(order: order, rects: rects, frame: window), [1, 2])
    }

    func testIoU() {
        let a = CGRect(x: 0, y: 0, width: 10, height: 10)
        XCTAssertEqual(ZoneGeometry.iou(a, a), 1, accuracy: 0.0001)
        XCTAssertEqual(ZoneGeometry.iou(a, CGRect(x: 20, y: 20, width: 5, height: 5)), 0)
    }

    func testNegativeSpacingIsClamped() {
        var layout = LayoutTemplates.columns(count: 2)
        layout.spacing = -50
        let rects = ZoneGeometry.rects(for: layout, in: screen)
        XCTAssertEqual(rects[0].minX, 0)
    }
}
