import CoreGraphics
import XCTest
@testable import Tessellarium

/// Stability and robustness: many monitors, hostile input, long repeated use.
final class StabilityTests: XCTestCase {
    /// A desk with six displays in global top-left coordinates, including negative origins
    /// (screens left of / above the main one) and a portrait monitor.
    let desk: [(name: String, frame: CGRect)] = [
        ("MacBook 14″", CGRect(x: 0, y: 0, width: 1512, height: 944)),
        ("27″ 1440p", CGRect(x: 1512, y: -500, width: 2560, height: 1415)),
        ("34″ 21:9", CGRect(x: -3440, y: -300, width: 3440, height: 1415)),
        ("49″ 32:9", CGRect(x: -1800, y: -1740, width: 5120, height: 1415)),
        ("Portrait 27″", CGRect(x: 4072, y: -1200, width: 1440, height: 2535)),
        ("38″ 3840×1600", CGRect(x: 5512, y: -400, width: 3840, height: 1575)),
    ]

    func testPresetsOnEveryMonitorOfABigDesk() {
        var rng = SystemRandomNumberGenerator()
        for display in desk {
            let screen = ScreenClass(aspect: Double(display.frame.width / display.frame.height))
            for preset in LayoutPresets.presets(for: screen) {
                let layout = preset.makeLayout()
                let rects = ZoneGeometry.rects(for: layout, in: display.frame)
                XCTAssertEqual(rects.count, layout.zones.count)
                for (i, r) in rects.enumerated() {
                    // Inside the display (1 pt rounding slack), never overlapping a neighbour.
                    XCTAssertTrue(display.frame.insetBy(dx: -1, dy: -1).contains(r), "\(display.name) \(preset.id)")
                    for j in rects.indices where j > i {
                        XCTAssertLessThanOrEqual(ZoneGeometry.area(r.intersection(rects[j])), 0, "\(display.name) \(preset.id) overlap")
                    }
                }
                // Every point on the display selects a valid zone or nothing, and the centre of each zone selects it.
                for _ in 0..<2_000 {
                    let p = CGPoint(x: .random(in: display.frame.minX...display.frame.maxX, using: &rng),
                                    y: .random(in: display.frame.minY...display.frame.maxY, using: &rng))
                    let selection = ZoneGeometry.selection(in: rects, point: p, anchor: nil, gapTolerance: 18)
                    XCTAssertTrue(selection.allSatisfy { rects.indices.contains($0) })
                }
                for (i, r) in rects.enumerated() {
                    XCTAssertEqual(ZoneGeometry.selection(in: rects, point: CGPoint(x: r.midX, y: r.midY), anchor: nil, gapTolerance: 18), [i])
                }
            }
        }
    }

    func testRandomLayoutsNeverBreakHitTesting() {
        var rng = SystemRandomNumberGenerator()
        for _ in 0..<500 {
            let zones = (0..<Int.random(in: 0...40, using: &rng)).map { _ in
                Zone(x: .random(in: -0.2...1.2, using: &rng), y: .random(in: -0.2...1.2, using: &rng),
                     w: .random(in: 0...1, using: &rng), h: .random(in: 0...1, using: &rng))
            }
            let bounds = desk.randomElement(using: &rng)!.frame
            let rects = ZoneGeometry.rects(zones: zones, spacing: .random(in: -10...60, using: &rng), in: bounds)
            XCTAssertTrue(rects.allSatisfy { $0.minX.isFinite && $0.minY.isFinite && $0.width >= 1 && $0.height >= 1 },
                          "every zone must map to a real rectangle, even thinner than the gap")
            let order = ZoneGeometry.spatialOrder(rects)
            XCTAssertEqual(Set(order), Set(rects.indices))
            for _ in 0..<50 {
                let p = CGPoint(x: .random(in: -6000...10000, using: &rng), y: .random(in: -3000...3000, using: &rng))
                let anchor: CGPoint? = Bool.random(using: &rng) ? CGPoint(x: bounds.midX, y: bounds.midY) : nil
                let selection = ZoneGeometry.selection(in: rects, point: p, anchor: anchor, gapTolerance: 18)
                XCTAssertTrue(selection.allSatisfy { rects.indices.contains($0) })
                _ = ZoneGeometry.union(selection.map { rects[$0] })
                _ = ZoneGeometry.coveredPositions(order: order, rects: rects, frame: CGRect(origin: p, size: CGSize(width: 800, height: 600)))
            }
        }
    }

    func testCorruptSettingsFilesNeverCrashAndFallBack() throws {
        var good = AppSettings()
        good.zones.layouts.append(LayoutPresets.preset(id: "suw-center-sides")!.makeLayout())
        let data = try JSONEncoder().encode(good)
        var rng = SystemRandomNumberGenerator()
        for cut in stride(from: 0, to: data.count, by: max(1, data.count / 200)) {
            _ = try? JSONDecoder().decode(AppSettings.self, from: data.prefix(cut))
        }
        for _ in 0..<300 {
            var bytes = [UInt8](data)
            for _ in 0..<8 { bytes[Int.random(in: 0..<bytes.count, using: &rng)] = .random(in: 0...255, using: &rng) }
            if let decoded = try? JSONDecoder().decode(AppSettings.self, from: Data(bytes)) {
                XCTAssertFalse(decoded.zones.layouts.isEmpty, "a damaged file must never leave you with no layouts")
            }
        }
    }

    func testVersionParserSurvivesGarbage() {
        var rng = SystemRandomNumberGenerator()
        let alphabet = Array("0123456789.-+vV abc\u{0}🔔")
        for _ in 0..<20_000 {
            let s = String((0..<Int.random(in: 0...16, using: &rng)).map { _ in alphabet.randomElement(using: &rng)! })
            if let v = SemanticVersion(s) {
                XCTAssertFalse(v < v)
                XCTAssertEqual(v, v)
            }
        }
        XCTAssertNil(SemanticVersion("99999999999999999999999.0.0"))
    }

    @MainActor
    func testThousandsOfUpdateChecksStayConsistent() async {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("tess-stab-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: url) }
        let store = SettingsStore(fileURL: url)
        store.settings.updates.notify = false
        var tag = 0
        let checker = UpdateChecker(store: store, installedVersion: "1.0.0") { request in
            tag += 1
            let version = tag % 4 == 0 ? "v0.9.\(tag)" : "v1.\(tag).0"
            let json = #"{"tag_name":"\#(version)","html_url":"https://example.invalid/\#(tag)","draft":false,"prerelease":\#(tag % 7 == 0)}"#
            return (Data(json.utf8), HTTPURLResponse(url: request.url!, statusCode: tag % 13 == 0 ? 503 : 200, httpVersion: nil, headerFields: nil)!)
        }
        var changes = 0
        checker.onAvailabilityChange = { _ in changes += 1 }
        let start = Date()
        for _ in 0..<3_000 {
            await checker.check(userInitiated: false)
            if let update = checker.available {
                XCTAssertLessThan(SemanticVersion("1.0.0")!, SemanticVersion(update.version)!)
            }
        }
        XCTAssertGreaterThan(changes, 0)
        XCTAssertNotEqual(checker.state, .checking)
        XCTAssertLessThan(Date().timeIntervalSince(start), 10, "3 000 checks (without network) must be quick")
    }
}
