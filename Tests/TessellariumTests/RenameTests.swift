import XCTest
@testable import Tessellarium

final class RenameTests: XCTestCase {
    private func items(_ names: [String], dir: String = "/tmp/x") -> [RenameItem] {
        names.map { RenameItem(name: $0, isDirectory: !$0.contains("."), parent: dir) }
    }

    private func names(_ previews: [RenamePreview]) -> [String] { previews.map(\.newName) }

    func testPlainReplaceInNameOnly() {
        var o = RenameOptions()
        o.search = "IMG"
        o.replace = "Wakacje"
        let p = RenameEngine.preview(items(["IMG_001.jpg", "img_002.JPG", "notes.txt"]), options: o)
        XCTAssertEqual(names(p), ["Wakacje_001.jpg", "Wakacje_002.JPG", "notes.txt"])
        XCTAssertEqual(p.map(\.status), [.renamed, .renamed, .unchanged])
    }

    func testCaseSensitiveAndFirstOnly() {
        var o = RenameOptions()
        o.search = "a"
        o.replace = "_"
        o.caseSensitive = true
        o.replaceAll = false
        XCTAssertEqual(names(RenameEngine.preview(items(["AaAa.txt"]), options: o)), ["A_Aa.txt"])
    }

    func testRegexWithGroupsAndNumbering() {
        var o = RenameOptions()
        o.useRegex = true
        o.search = #"^(\d{4})-(\d{2})-(\d{2}).*$"#
        o.replace = "$3.$2.$1 zdjęcie {n}"
        o.counterPadding = 3
        let p = RenameEngine.preview(items(["2026-12-15 beach.jpg", "2026-12-16 hills.jpg"]), options: o)
        XCTAssertEqual(names(p), ["15.12.2026 zdjęcie 001.jpg", "16.12.2026 zdjęcie 002.jpg"])
    }

    func testEmptySearchWithCounterRenamesEverything() {
        var o = RenameOptions()
        o.replace = "Photo {n}"
        o.counterStart = 10
        o.counterStep = 5
        XCTAssertEqual(names(RenameEngine.preview(items(["a.png", "b.png"]), options: o)), ["Photo 10.png", "Photo 15.png"])
    }

    func testExtensionScopeAndCase() {
        var o = RenameOptions()
        o.scope = .extensionOnly
        o.textCase = .lower
        XCTAssertEqual(names(RenameEngine.preview(items(["Report.PDF", "Folder"]), options: o)), ["Report.pdf", "Folder"])
        o.scope = .nameOnly
        o.textCase = .title
        XCTAssertEqual(names(RenameEngine.preview(items(["my holiday photo.JPG"]), options: o)), ["My Holiday Photo.JPG"])
    }

    func testFoldersCanBeSkipped() {
        var o = RenameOptions()
        o.search = "x"
        o.replace = "y"
        o.includeFolders = false
        let p = RenameEngine.preview(items(["x.txt", "xdir"]), options: o)
        XCTAssertEqual(p.map(\.status), [.renamed, .skipped])
    }

    func testClashesAreFlaggedNotOverwritten() {
        var o = RenameOptions()
        o.useRegex = true
        o.search = #"\d"#
        o.replace = ""
        let p = RenameEngine.preview(items(["a1.txt", "a2.txt"]), options: o)
        XCTAssertEqual(p.map(\.status), [.duplicate, .duplicate])

        var keep = RenameOptions()
        keep.search = "draft"
        keep.replace = "final"
        let q = RenameEngine.preview(items(["draft.txt"]), options: keep, existing: ["/tmp/x": ["final.txt"]])
        XCTAssertEqual(q[0].status, .duplicate)
    }

    func testSwapsAreAllowed() {
        // a → b and b → a in one batch is fine: nothing else holds those names.
        var o = RenameOptions()
        o.useRegex = true
        o.search = "^(a|b)$"
        o.replace = "x$1"
        let p = RenameEngine.preview(items(["a", "b"]), options: o)
        XCTAssertEqual(p.map(\.status), [.renamed, .renamed])
    }

    func testInvalidNamesAndRegex() {
        var o = RenameOptions()
        o.search = "a"
        o.replace = "/"
        XCTAssertEqual(RenameEngine.preview(items(["a.txt"]), options: o)[0].status, .invalid(L("znak / lub :", "contains / or :")))
        o.useRegex = true
        o.search = "(("
        XCTAssertNotNil(RenameEngine.regexError(o))
        XCTAssertEqual(RenameEngine.preview(items(["a.txt"]), options: o)[0].status, .unchanged)
    }

    func testHiddenFilesAndDotsInNames() {
        XCTAssertEqual(RenameEngine.split(".gitignore", isDirectory: false).1, nil)
        XCTAssertEqual(RenameEngine.split("archive.tar.gz", isDirectory: false).0, "archive.tar")
        XCTAssertEqual(RenameEngine.split("My.App", isDirectory: true).1, nil)
    }

    func testExecutorRenamesSwapsCaseAndUndoes() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("rename-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        for name in ["a.txt", "b.txt", "photo.JPG"] {
            try Data(name.utf8).write(to: dir.appendingPathComponent(name))
        }
        let moves = [
            RenameMove(from: dir.appendingPathComponent("a.txt"), to: dir.appendingPathComponent("b.txt")),
            RenameMove(from: dir.appendingPathComponent("b.txt"), to: dir.appendingPathComponent("a.txt")),
            RenameMove(from: dir.appendingPathComponent("photo.JPG"), to: dir.appendingPathComponent("photo.jpg")),
        ]
        let outcome = RenameExecutor.apply(moves)
        XCTAssertEqual(outcome.done.count, 3)
        XCTAssertTrue(outcome.failed.isEmpty)
        XCTAssertEqual(try String(contentsOf: dir.appendingPathComponent("b.txt"), encoding: .utf8), "a.txt")
        let listing = try FileManager.default.contentsOfDirectory(atPath: dir.path).sorted()
        XCTAssertEqual(listing, ["a.txt", "b.txt", "photo.jpg"])

        let undo = RenameExecutor.apply(outcome.done.map { RenameMove(from: $0.to, to: $0.from) })
        XCTAssertEqual(undo.done.count, 3)
        XCTAssertEqual(try String(contentsOf: dir.appendingPathComponent("a.txt"), encoding: .utf8), "a.txt")
        XCTAssertTrue(try FileManager.default.contentsOfDirectory(atPath: dir.path).contains("photo.JPG"))
    }

    func testExecutorNeverOverwrites() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("rename-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        try Data("one".utf8).write(to: dir.appendingPathComponent("one.txt"))
        try Data("two".utf8).write(to: dir.appendingPathComponent("two.txt"))
        let outcome = RenameExecutor.apply([RenameMove(from: dir.appendingPathComponent("one.txt"), to: dir.appendingPathComponent("two.txt"))])
        XCTAssertEqual(outcome.failed.count, 1)
        XCTAssertEqual(try String(contentsOf: dir.appendingPathComponent("two.txt"), encoding: .utf8), "two")
        XCTAssertEqual(try String(contentsOf: dir.appendingPathComponent("one.txt"), encoding: .utf8), "one")
    }
}
