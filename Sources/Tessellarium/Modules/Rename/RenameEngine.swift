import Foundation

// Pure logic for PowerRename-style bulk renaming. No file system access here, so every
// rule can be unit tested; RenameExecutor does the actual moves.

enum RenameScope: String, Codable, CaseIterable, Identifiable {
    case nameOnly, extensionOnly, nameAndExtension
    var id: String { rawValue }

    var title: String {
        switch self {
        case .nameOnly: return L("Tylko nazwa", "Name only")
        case .extensionOnly: return L("Tylko rozszerzenie", "Extension only")
        case .nameAndExtension: return L("Nazwa i rozszerzenie", "Name and extension")
        }
    }
}

enum TextCase: String, Codable, CaseIterable, Identifiable {
    case unchanged, lower, upper, title, sentence
    var id: String { rawValue }

    var title: String {
        switch self {
        case .unchanged: return L("Bez zmian", "Unchanged")
        case .lower: return L("małe litery", "lowercase")
        case .upper: return L("WIELKIE LITERY", "UPPERCASE")
        case .title: return L("Każde Słowo Wielką", "Title Case")
        case .sentence: return L("Pierwsza wielka", "Sentence case")
        }
    }
}

struct RenameOptions: Codable, Equatable {
    var search = ""
    var replace = ""
    var useRegex = false
    var caseSensitive = false
    var replaceAll = true
    var scope: RenameScope = .nameOnly
    var textCase: TextCase = .unchanged
    var includeFiles = true
    var includeFolders = true
    /// `{n}` in the replacement (or numbering on) counts items from here.
    var counterStart = 1
    var counterStep = 1
    var counterPadding = 1

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = RenameOptions()
        search = (try? c.decodeIfPresent(String.self, forKey: .search)) ?? d.search
        replace = (try? c.decodeIfPresent(String.self, forKey: .replace)) ?? d.replace
        useRegex = (try? c.decodeIfPresent(Bool.self, forKey: .useRegex)) ?? d.useRegex
        caseSensitive = (try? c.decodeIfPresent(Bool.self, forKey: .caseSensitive)) ?? d.caseSensitive
        replaceAll = (try? c.decodeIfPresent(Bool.self, forKey: .replaceAll)) ?? d.replaceAll
        scope = (try? c.decodeIfPresent(RenameScope.self, forKey: .scope)) ?? d.scope
        textCase = (try? c.decodeIfPresent(TextCase.self, forKey: .textCase)) ?? d.textCase
        includeFiles = (try? c.decodeIfPresent(Bool.self, forKey: .includeFiles)) ?? d.includeFiles
        includeFolders = (try? c.decodeIfPresent(Bool.self, forKey: .includeFolders)) ?? d.includeFolders
        counterStart = (try? c.decodeIfPresent(Int.self, forKey: .counterStart)) ?? d.counterStart
        counterStep = (try? c.decodeIfPresent(Int.self, forKey: .counterStep)) ?? d.counterStep
        counterPadding = (try? c.decodeIfPresent(Int.self, forKey: .counterPadding)) ?? d.counterPadding
    }
}

struct RenameItem: Equatable {
    var name: String
    var isDirectory: Bool
    /// The folder it lives in; two items only clash when they end up in the same folder.
    var parent: String
}

struct RenamePreview: Equatable {
    enum Status: Equatable {
        case unchanged
        case renamed
        /// Skipped because of folder/file filters.
        case skipped
        case invalid(String)
        case duplicate
    }

    var original: String
    var newName: String
    var status: Status

    var willRename: Bool { status == .renamed }
}

enum RenameEngine {
    /// Rejects an invalid regular expression up front, with the reason.
    static func regexError(_ options: RenameOptions) -> String? {
        guard options.useRegex, !options.search.isEmpty else { return nil }
        do {
            _ = try NSRegularExpression(pattern: options.search, options: options.caseSensitive ? [] : [.caseInsensitive])
            return nil
        } catch {
            return L("Błędne wyrażenie regularne", "Invalid regular expression")
        }
    }

    /// New names for all items, in order. `existing` are names already in each folder
    /// (path of folder → names) that are not part of this rename, to catch clashes.
    static func preview(_ items: [RenameItem], options: RenameOptions,
                        existing: [String: Set<String>] = [:]) -> [RenamePreview] {
        let regex: NSRegularExpression? = {
            guard options.useRegex, !options.search.isEmpty else { return nil }
            return try? NSRegularExpression(pattern: options.search, options: options.caseSensitive ? [] : [.caseInsensitive])
        }()
        if options.useRegex && !options.search.isEmpty && regex == nil {
            return items.map { RenamePreview(original: $0.name, newName: $0.name, status: .unchanged) }
        }

        var counter = options.counterStart
        var results: [RenamePreview] = []
        for item in items {
            let included = item.isDirectory ? options.includeFolders : options.includeFiles
            guard included else {
                results.append(RenamePreview(original: item.name, newName: item.name, status: .skipped))
                continue
            }
            let newName = rename(item, options: options, regex: regex, counter: counter)
            counter += options.counterStep
            let status: RenamePreview.Status
            if newName == item.name {
                status = .unchanged
            } else if let problem = invalidReason(newName) {
                status = .invalid(problem)
            } else {
                status = .renamed
            }
            results.append(RenamePreview(original: item.name, newName: newName, status: status))
        }

        // Two items with the same final name in one folder, or a name taken by a file
        // that isn't being renamed: mark them, never overwrite anything.
        var finalNames: [String: [Int]] = [:]
        for (i, item) in items.enumerated() {
            finalNames[item.parent + "/" + results[i].newName.lowercased(), default: []].append(i)
        }
        let renamedAway = Set(items.indices.filter { results[$0].willRename }.map { items[$0].parent + "/" + items[$0].name.lowercased() })
        for (i, item) in items.enumerated() where results[i].willRename {
            let key = item.parent + "/" + results[i].newName.lowercased()
            let clashesInBatch = (finalNames[key]?.count ?? 0) > 1
            let others = existing[item.parent] ?? []
            let takenOutside = others.contains { $0.lowercased() == results[i].newName.lowercased() }
                && !renamedAway.contains(key)
            if clashesInBatch || takenOutside {
                results[i].status = .duplicate
            }
        }
        return results
    }

    static func rename(_ item: RenameItem, options: RenameOptions, regex: NSRegularExpression?, counter: Int) -> String {
        let (base, ext) = split(item.name, isDirectory: item.isDirectory)
        let counterText = padded(counter, to: options.counterPadding)

        func transform(_ part: String) -> String {
            var out = part
            if !options.search.isEmpty {
                let template = options.replace.replacingOccurrences(of: "{n}", with: counterText)
                if let regex {
                    out = replaceRegex(regex, in: part, template: template, all: options.replaceAll)
                } else {
                    out = replacePlain(options.search, in: part, with: template,
                                       caseSensitive: options.caseSensitive, all: options.replaceAll)
                }
            } else if options.replace.contains("{n}") {
                // Empty search + "{n}" in replace: the whole part becomes the template (e.g. "Photo {n}").
                out = options.replace.replacingOccurrences(of: "{n}", with: counterText)
            }
            return applyCase(options.textCase, to: out)
        }

        switch options.scope {
        case .nameOnly:
            return join(transform(base), ext)
        case .extensionOnly:
            guard let ext else { return item.name }
            return join(base, transform(ext))
        case .nameAndExtension:
            return transform(item.name)
        }
    }

    // MARK: Helpers

    /// "photo.final.jpg" → ("photo.final", "jpg"); hidden files and folders have no extension.
    static func split(_ name: String, isDirectory: Bool) -> (String, String?) {
        guard !isDirectory, let dot = name.lastIndex(of: "."), dot != name.startIndex,
              name.index(after: dot) != name.endIndex else { return (name, nil) }
        return (String(name[..<dot]), String(name[name.index(after: dot)...]))
    }

    private static func join(_ base: String, _ ext: String?) -> String {
        guard let ext, !ext.isEmpty else { return base }
        return base + "." + ext
    }

    private static func padded(_ n: Int, to width: Int) -> String {
        let s = String(abs(n))
        let body = s.count >= width ? s : String(repeating: "0", count: width - s.count) + s
        return n < 0 ? "-" + body : body
    }

    private static func replacePlain(_ search: String, in text: String, with replacement: String,
                                     caseSensitive: Bool, all: Bool) -> String {
        let opts: String.CompareOptions = caseSensitive ? [] : [.caseInsensitive]
        if all { return text.replacingOccurrences(of: search, with: replacement, options: opts) }
        guard let range = text.range(of: search, options: opts) else { return text }
        return text.replacingCharacters(in: range, with: replacement)
    }

    private static func replaceRegex(_ regex: NSRegularExpression, in text: String, template: String, all: Bool) -> String {
        let full = NSRange(text.startIndex..., in: text)
        if all {
            return regex.stringByReplacingMatches(in: text, range: full, withTemplate: template)
        }
        guard let match = regex.firstMatch(in: text, range: full),
              let range = Range(match.range, in: text) else { return text }
        let replacement = regex.replacementString(for: match, in: text, offset: 0, template: template)
        return text.replacingCharacters(in: range, with: replacement)
    }

    static func applyCase(_ textCase: TextCase, to text: String) -> String {
        switch textCase {
        case .unchanged: return text
        case .lower: return text.lowercased()
        case .upper: return text.uppercased()
        case .title: return text.capitalized
        case .sentence:
            let lower = text.lowercased()
            guard let first = lower.first else { return lower }
            return first.uppercased() + lower.dropFirst()
        }
    }

    /// Names macOS (Finder) won't accept.
    static func invalidReason(_ name: String) -> String? {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty { return L("pusta nazwa", "empty name") }
        if name.contains("/") || name.contains(":") { return L("znak / lub :", "contains / or :") }
        if name == "." || name == ".." { return L("niedozwolona nazwa", "reserved name") }
        if name.utf8.count > 255 { return L("za długa nazwa", "name too long") }
        return nil
    }
}
