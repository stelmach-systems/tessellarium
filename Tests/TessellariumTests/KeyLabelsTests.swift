import XCTest
@testable import Tessellarium

final class KeyLabelsTests: XCTestCase {
    func testShortcutsInEachStyle() {
        XCTAssertEqual(KeyLabels.format("⌃⌥⇧H", style: .mac), "Ctrl + Option + Shift + H")
        XCTAssertEqual(KeyLabels.format("⌃⌥⇧H", style: .windows), "Ctrl + Alt + Shift + H")
        XCTAssertEqual(KeyLabels.format("⌃⌥⇧H", style: .symbols), "⌃⌥⇧H")
        XCTAssertEqual(KeyLabels.format("⌘Tab", style: .windows), "Win + Tab")
    }

    func testSpacesArrowsAndKeySymbols() {
        XCTAssertEqual(KeyLabels.format("⌃⌥ ← / →", style: .mac), "Ctrl + Option + ← / →")
        XCTAssertEqual(KeyLabels.format("⌃⌥ ↩", style: .mac), "Ctrl + Option + Enter")
        XCTAssertEqual(KeyLabels.format("⌥⌫", style: .windows), "Alt + Backspace")
        XCTAssertEqual(KeyLabels.format("⌃⌥ 1 … 9", style: .mac), "Ctrl + Option + 1 … 9")
    }

    func testSymbolsInsideSentences() {
        XCTAssertEqual(KeyLabels.format("przeciągnij okno z ⇧ albo użyj skrótów ⌃⌥", style: .mac),
                       "przeciągnij okno z Shift albo użyj skrótów Ctrl + Option")
        XCTAssertEqual(KeyLabels.format("• ⌃← i ⌃→ normalnie", style: .mac), "• Ctrl + ← i Ctrl + → normalnie")
        XCTAssertEqual(KeyLabels.format("⌃ ↔ ⌘", style: .windows), "Ctrl ↔ Win")
        XCTAssertEqual(KeyLabels.format("⌘ alone", style: .mac), "Cmd alone")
        XCTAssertEqual(KeyLabels.format("No symbols here", style: .mac), "No symbols here")
    }

    func testOldSettingsDefaultToNames() throws {
        let old = try JSONDecoder().decode(AppSettings.self, from: Data(#"{"language":"pl"}"#.utf8))
        XCTAssertEqual(old.keyLabels, .mac)
    }
}
