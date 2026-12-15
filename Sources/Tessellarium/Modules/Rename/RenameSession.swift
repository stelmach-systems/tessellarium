import AppKit
import Combine
import os

let renameLog = Logger(subsystem: "io.github.stelmach-systems.Tessellarium", category: "rename")

struct RenameSettings: Codable, Equatable {
    var options = RenameOptions()
    var hotkeysEnabled = true

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        options = (try? c.decodeIfPresent(RenameOptions.self, forKey: .options)) ?? RenameOptions()
        hotkeysEnabled = (try? c.decodeIfPresent(Bool.self, forKey: .hotkeysEnabled)) ?? true
    }
}

struct RenameMove: Equatable {
    var from: URL
    var to: URL
}

/// Moves files on disk. Each file goes through a temporary name first, so swaps
/// (a → b, b → a) and case-only changes (photo.JPG → photo.jpg) work, and nothing
/// is ever overwritten.
enum RenameExecutor {
    struct Outcome {
        var done: [RenameMove] = []
        var failed: [(name: String, reason: String)] = []
    }

    static func apply(_ moves: [RenameMove], fileManager: FileManager = .default) -> Outcome {
        var outcome = Outcome()
        // Deepest paths first, so renaming a folder never breaks the paths of files inside it.
        let ordered = moves.sorted { $0.from.pathComponents.count > $1.from.pathComponents.count }
        var staged: [(move: RenameMove, temp: URL)] = []
        for move in ordered {
            let temp = move.from.deletingLastPathComponent()
                .appendingPathComponent(".tessellarium-rename-\(UUID().uuidString)")
            do {
                try fileManager.moveItem(at: move.from, to: temp)
                staged.append((move, temp))
            } catch {
                outcome.failed.append((move.from.lastPathComponent, error.localizedDescription))
            }
        }
        for (move, temp) in staged {
            if fileManager.fileExists(atPath: move.to.path) {
                try? fileManager.moveItem(at: temp, to: move.from)
                outcome.failed.append((move.from.lastPathComponent, L("taka nazwa już istnieje", "that name already exists")))
                continue
            }
            do {
                try fileManager.moveItem(at: temp, to: move.to)
                outcome.done.append(move)
            } catch {
                try? fileManager.moveItem(at: temp, to: move.from)
                outcome.failed.append((move.from.lastPathComponent, error.localizedDescription))
            }
        }
        return outcome
    }
}

/// The files in the rename window, the options, and the live preview.
@MainActor
final class RenameSession: ObservableObject {
    @Published private(set) var urls: [URL] = []
    @Published var options: RenameOptions {
        didSet { recompute(); onOptionsChange?(options) }
    }
    @Published private(set) var previews: [RenamePreview] = []
    @Published private(set) var lastBatch: [RenameMove] = []
    @Published var message: String?

    var onOptionsChange: ((RenameOptions) -> Void)?

    init(options: RenameOptions) {
        self.options = options
    }

    var regexError: String? { RenameEngine.regexError(options) }
    var renameCount: Int { previews.filter(\.willRename).count }
    var problemCount: Int {
        previews.filter { if case .duplicate = $0.status { return true }; if case .invalid = $0.status { return true }; return false }.count
    }

    func add(_ newURLs: [URL]) {
        let known = Set(urls.map(\.standardizedFileURL))
        let fresh = newURLs.map(\.standardizedFileURL).filter { !known.contains($0) }
        urls.append(contentsOf: fresh)
        urls.sort { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
        message = nil
        recompute()
    }

    func clear() {
        urls.removeAll()
        recompute()
    }

    func remove(at index: Int) {
        guard urls.indices.contains(index) else { return }
        urls.remove(at: index)
        recompute()
    }

    func recompute() {
        let items = urls.map { url in
            RenameItem(name: url.lastPathComponent,
                       isDirectory: (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false,
                       parent: url.deletingLastPathComponent().path)
        }
        // Names already in each folder that are not part of this rename.
        var existing: [String: Set<String>] = [:]
        let batch = Set(urls.map(\.path))
        for parent in Set(items.map(\.parent)) {
            let names = (try? FileManager.default.contentsOfDirectory(atPath: parent)) ?? []
            existing[parent] = Set(names.filter { !batch.contains(parent + "/" + $0) })
        }
        previews = RenameEngine.preview(items, options: options, existing: existing)
    }

    func apply() {
        let moves = zip(urls, previews).compactMap { url, preview -> RenameMove? in
            guard preview.willRename else { return nil }
            return RenameMove(from: url, to: url.deletingLastPathComponent().appendingPathComponent(preview.newName))
        }
        guard !moves.isEmpty else { return }
        let outcome = RenameExecutor.apply(moves)
        lastBatch = outcome.done
        renameLog.info("Renamed \(outcome.done.count, privacy: .public) items, \(outcome.failed.count, privacy: .public) failed")
        // Keep working with the new names.
        let renamed = Dictionary(uniqueKeysWithValues: outcome.done.map { ($0.from.standardizedFileURL, $0.to.standardizedFileURL) })
        urls = urls.map { renamed[$0.standardizedFileURL] ?? $0 }
        if outcome.failed.isEmpty {
            message = L("Zmieniono nazwy: \(outcome.done.count).", "Renamed \(outcome.done.count) items.")
        } else {
            let first = outcome.failed[0]
            message = L("Zmieniono \(outcome.done.count), nie udało się \(outcome.failed.count) (np. \(first.name): \(first.reason)).",
                        "Renamed \(outcome.done.count), \(outcome.failed.count) failed (e.g. \(first.name): \(first.reason)).")
        }
        recompute()
    }

    func undo() {
        guard !lastBatch.isEmpty else { return }
        let reversed = lastBatch.map { RenameMove(from: $0.to, to: $0.from) }
        let outcome = RenameExecutor.apply(reversed)
        let restored = Dictionary(uniqueKeysWithValues: outcome.done.map { ($0.from.standardizedFileURL, $0.to.standardizedFileURL) })
        urls = urls.map { restored[$0.standardizedFileURL] ?? $0 }
        lastBatch = []
        message = outcome.failed.isEmpty
            ? L("Cofnięto: \(outcome.done.count).", "Undone: \(outcome.done.count).")
            : L("Cofnięto \(outcome.done.count), nie udało się \(outcome.failed.count).", "Undid \(outcome.done.count), \(outcome.failed.count) failed.")
        recompute()
    }

    /// The files selected in Finder (asks once for permission to talk to Finder).
    static func finderSelection() -> [URL] {
        let source = """
        tell application "Finder"
            set out to {}
            repeat with f in (get selection)
                set end of out to POSIX path of (f as alias)
            end repeat
            return out
        end tell
        """
        var error: NSDictionary?
        guard let result = NSAppleScript(source: source)?.executeAndReturnError(&error) else {
            renameLog.notice("Finder selection unavailable")
            return []
        }
        var paths: [String] = []
        if result.numberOfItems > 0 {
            for i in 1...result.numberOfItems {
                if let path = result.atIndex(i)?.stringValue { paths.append(path) }
            }
        } else if let single = result.stringValue {
            paths = [single]
        }
        return paths.map { URL(fileURLWithPath: $0) }
    }
}
