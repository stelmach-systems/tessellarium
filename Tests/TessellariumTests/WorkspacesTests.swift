import XCTest
@testable import Tessellarium

final class WorkspacesTests: XCTestCase {
    private let visible = CGRect(x: 0, y: 25, width: 2000, height: 1000)
    private let layout = ZoneLayout(name: "Two", zones: [Zone(x: 0, y: 0, w: 0.5, h: 1), Zone(x: 0.5, y: 0, w: 0.5, h: 1)], spacing: 0)

    func testZoneTargetIsZoneRect() {
        let r = WorkspacePlanner.target(for: .zones([1]), visible: visible, layout: layout)
        XCTAssertEqual(r, CGRect(x: 1000, y: 25, width: 1000, height: 1000))
    }

    func testSeveralZonesGiveUnion() {
        let r = WorkspacePlanner.target(for: .zones([0, 1]), visible: visible, layout: layout)
        XCTAssertEqual(r, visible)
    }

    func testMissingZoneOrLayoutLeavesWindow() {
        XCTAssertNil(WorkspacePlanner.target(for: .zones([5]), visible: visible, layout: layout))
        XCTAssertNil(WorkspacePlanner.target(for: .zones([0]), visible: visible, layout: nil))
        XCTAssertNil(WorkspacePlanner.target(for: .keep, visible: visible, layout: layout))
    }

    func testFrameTargetIsRelative() {
        let r = WorkspacePlanner.target(for: .frame(x: 0.25, y: 0.5, w: 0.5, h: 0.5), visible: visible, layout: nil)
        XCTAssertEqual(r, CGRect(x: 500, y: 525, width: 1000, height: 500))
    }

    func testCaptureRecognisesZone() {
        let frame = CGRect(x: 1004, y: 27, width: 994, height: 996)
        XCTAssertEqual(WorkspacePlanner.placement(for: frame, visible: visible, layout: layout), .zones([1]))
    }

    func testCaptureRecognisesSpan() {
        XCTAssertEqual(WorkspacePlanner.placement(for: visible, visible: visible, layout: layout), .zones([0, 1]))
    }

    func testCaptureFallsBackToRelativeFrame() {
        let frame = CGRect(x: 500, y: 275, width: 800, height: 500)
        XCTAssertEqual(WorkspacePlanner.placement(for: frame, visible: visible, layout: layout),
                       .frame(x: 0.25, y: 0.25, w: 0.4, h: 0.5))
    }

    func testScreenFallbacks() {
        let screens = [WorkspaceScreen(id: "A", visible: visible), WorkspaceScreen(id: "B", visible: visible.offsetBy(dx: 2000, dy: 0))]
        XCTAssertEqual(WorkspacePlanner.screen(for: WorkspaceApp(bundleID: "x", name: "x", screenID: "B"), in: screens)?.id, "B")
        XCTAssertEqual(WorkspacePlanner.screen(for: WorkspaceApp(bundleID: "x", name: "x", screenID: "Z", screenIndex: 1), in: screens)?.id, "B")
        XCTAssertEqual(WorkspacePlanner.screen(for: WorkspaceApp(bundleID: "x", name: "x", screenID: "Z", screenIndex: 7), in: screens)?.id, "A")
    }

    func testCodableRoundTripAndTolerantDecode() throws {
        var settings = WorkspacesSettings()
        settings.workspaces = [Workspace(name: "Dev", apps: [
            WorkspaceApp(bundleID: "com.apple.Safari", name: "Safari", screenID: "A", placement: .zones([0])),
            WorkspaceApp(bundleID: "com.apple.Terminal", name: "Terminal", placement: .frame(x: 0, y: 0, w: 0.5, h: 0.5)),
        ])]
        let data = try JSONEncoder().encode(settings)
        XCTAssertEqual(try JSONDecoder().decode(WorkspacesSettings.self, from: data), settings)

        let old = Data(#"{"workspaces":[{"name":"Old","apps":[{"bundleID":"com.apple.Notes"}]}]}"#.utf8)
        let decoded = try JSONDecoder().decode(WorkspacesSettings.self, from: old)
        XCTAssertEqual(decoded.workspaces.first?.apps.first?.placement, .keep)
        XCTAssertTrue(decoded.hotkeysEnabled)
        XCTAssertTrue(decoded.workspaces.first?.applyLayouts ?? false)
    }

    func testNextNameSkipsUsed() {
        let base = L("Obszar roboczy", "Workspace")
        XCTAssertEqual(WorkspacePlanner.nextName(existing: [Workspace(name: "\(base) 2")]), "\(base) 3")
    }
}
