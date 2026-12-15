import CoreGraphics
import XCTest
@testable import Tessellarium

/// Load tests for the code that runs on every mouse-drag event (up to 120 Hz on ProMotion).
final class PerformanceTests: XCTestCase {
    let screen = CGRect(x: 0, y: 0, width: 5120, height: 1440)

    func testHitTestingThroughputTypicalLayout() {
        let rects = ZoneGeometry.rects(for: LayoutTemplates.sides(center: 0.5), in: screen)
        let points = (0..<100_000).map { i in CGPoint(x: CGFloat(i % 5120), y: CGFloat((i * 7) % 1440)) }
        measure {
            var hits = 0
            for p in points {
                hits &+= ZoneGeometry.selection(in: rects, point: p, anchor: nil, gapTolerance: 18).count
            }
            XCTAssertGreaterThan(hits, 0)
        }
    }

    func testHitTestingStressHugeLayout() {
        // 10×10 grid = 100 zones, far beyond real use.
        let rects = ZoneGeometry.rects(for: LayoutTemplates.grid(rows: 10, columns: 10), in: screen)
        let points = (0..<20_000).map { i in CGPoint(x: CGFloat((i * 13) % 5120), y: CGFloat((i * 7) % 1440)) }
        measure {
            for (i, p) in points.enumerated() {
                _ = ZoneGeometry.selection(in: rects, point: p, anchor: i % 3 == 0 ? CGPoint(x: 10, y: 10) : nil, gapTolerance: 18)
            }
        }
    }

    func testRectComputationThroughput() {
        let layouts = LayoutTemplates.defaultLayouts() + [LayoutTemplates.grid(rows: 6, columns: 10)]
        measure {
            for _ in 0..<20_000 {
                for layout in layouts {
                    _ = ZoneGeometry.rects(for: layout, in: screen)
                }
            }
        }
    }

    func testSettingsEncodeDecodeWithManyLayouts() throws {
        var settings = AppSettings()
        for i in 0..<200 { settings.zones.layouts.append(LayoutTemplates.grid(rows: 1 + i % 6, columns: 1 + i % 10)) }
        measure {
            let data = try! JSONEncoder().encode(settings)
            _ = try! JSONDecoder().decode(AppSettings.self, from: data)
        }
    }

    /// Hard budget: one drag event's zone math must stay far below a 120 Hz frame (8.3 ms).
    func testPerEventBudget() {
        let rects = ZoneGeometry.rects(for: LayoutTemplates.grid(rows: 6, columns: 10), in: screen)
        let n = 50_000
        let start = DispatchTime.now().uptimeNanoseconds
        for i in 0..<n {
            let p = CGPoint(x: CGFloat((i * 31) % 5120), y: CGFloat((i * 17) % 1440))
            let sel = ZoneGeometry.selection(in: rects, point: p, anchor: nil, gapTolerance: 18)
            _ = ZoneGeometry.union(sel.map { rects[$0] })
        }
        let perEventMicros = Double(DispatchTime.now().uptimeNanoseconds - start) / Double(n) / 1000
        print("Zone math per drag event: \(String(format: "%.2f", perEventMicros)) µs")
        XCTAssertLessThan(perEventMicros, 100, "zone math must take well under 0.1 ms per event")
    }
}
