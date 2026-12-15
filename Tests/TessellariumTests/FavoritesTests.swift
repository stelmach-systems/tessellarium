import XCTest
@testable import Tessellarium

final class FavoritesTests: XCTestCase {
    private func layouts(_ n: Int) -> [ZoneLayout] {
        (0..<n).map { LayoutTemplates.columns(count: 1 + $0 % 6).renamed("L\($0)") }
    }

    func testMenuShowsFirstFewWhenNoFavourites() {
        let all = layouts(120)
        let shown = ZoneLayout.menuSelection(from: all, active: all[0].id)
        XCTAssertEqual(shown.map(\.name), (0..<8).map { "L\($0)" })
    }

    func testMenuShowsFavouritesInYourOrderPlusActive() {
        var all = layouts(120)
        for i in [90, 3, 57] { all[i].favorite = true }
        let shown = ZoneLayout.menuSelection(from: all, active: all[110].id)
        XCTAssertEqual(shown.map(\.name), ["L3", "L57", "L90", "L110"])

        let activeIsFavourite = ZoneLayout.menuSelection(from: all, active: all[57].id)
        XCTAssertEqual(activeIsFavourite.map(\.name), ["L3", "L57", "L90"])
    }

    func testMoveOntoAnotherLayout() {
        var all = layouts(5)
        ZoneLayout.move(all[4].id, onto: all[1].id, in: &all)   // drag up: lands before the target
        XCTAssertEqual(all.map(\.name), ["L0", "L4", "L1", "L2", "L3"])
        ZoneLayout.move(all[0].id, onto: all[3].id, in: &all)   // drag down: lands after the target
        XCTAssertEqual(all.map(\.name), ["L4", "L1", "L2", "L0", "L3"])
        ZoneLayout.move(all[2].id, onto: all[2].id, in: &all)   // onto itself: nothing happens
        XCTAssertEqual(all.map(\.name), ["L4", "L1", "L2", "L0", "L3"])
        ZoneLayout.move(UUID(), onto: all[0].id, in: &all)      // unknown id: nothing happens
        XCTAssertEqual(all.count, 5)
    }

    func testOldLayoutsWithoutFavouriteFieldStillLoad() throws {
        let json = #"{"zones":{"layouts":[{"id":"3F2504E0-4F89-11D3-9A0C-0305E82C3301","name":"Old","kind":"columns","spacing":10,"zones":[{"id":"3F2504E0-4F89-11D3-9A0C-0305E82C3302","x":0,"y":0,"w":1,"h":1}]}]}}"#
        let settings = try JSONDecoder().decode(AppSettings.self, from: Data(json.utf8))
        XCTAssertEqual(settings.zones.layouts.map(\.name), ["Old"])
        XCTAssertFalse(settings.zones.layouts[0].favorite)

        var again = settings
        again.zones.layouts[0].favorite = true
        let decoded = try JSONDecoder().decode(AppSettings.self, from: JSONEncoder().encode(again))
        XCTAssertTrue(decoded.zones.layouts[0].favorite)
    }
}

private extension ZoneLayout {
    func renamed(_ name: String) -> ZoneLayout {
        var copy = self
        copy.name = name
        return copy
    }
}
