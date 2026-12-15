import Foundation

/// How shortcuts are written in the interface.
enum KeyLabelStyle: String, Codable, CaseIterable, Identifiable {
    /// ⌃⌥⇧⌘, as in macOS menus.
    case symbols
    /// Ctrl + Option + Shift + Cmd.
    case mac
    /// Ctrl + Alt + Shift + Win, the names printed on a PC keyboard.
    case windows

    var id: String { rawValue }

    var title: String {
        switch self {
        case .symbols: return L("Symbole Maca (⌃ ⌥ ⇧ ⌘)", "Mac symbols (⌃ ⌥ ⇧ ⌘)")
        case .mac: return L("Nazwy Maca (Ctrl, Option, Cmd)", "Mac names (Ctrl, Option, Cmd)")
        case .windows: return L("Nazwy z Windowsa (Ctrl, Alt, Win)", "Windows names (Ctrl, Alt, Win)")
        }
    }
}

enum KeyLabels {
    /// Set from the settings store, like the UI language.
    nonisolated(unsafe) static var style: KeyLabelStyle = .mac

    private static let modifiers: Set<Character> = ["⌃", "⌥", "⇧", "⌘"]

    static func name(of symbol: Character, style: KeyLabelStyle) -> String {
        switch (symbol, style) {
        case ("⌃", _): return "Ctrl"
        case ("⌥", .windows): return "Alt"
        case ("⌥", _): return "Option"
        case ("⇧", _): return "Shift"
        case ("⌘", .windows): return "Win"
        case ("⌘", _): return "Cmd"
        default: return String(symbol)
        }
    }

    private static func keyName(_ symbol: Character, style: KeyLabelStyle) -> String? {
        switch symbol {
        case "⌫": return "Backspace"
        case "⌦": return "Delete"
        case "↩": return "Enter"
        case "⇥": return "Tab"
        case "⇪": return "Caps Lock"
        default: return nil
        }
    }

    /// Rewrites every run of modifier symbols in `text`: "⌃⌥⇧H" becomes "Ctrl + Option + Shift + H",
    /// "⌃← i ⌃→" becomes "Ctrl + ← i Ctrl + →". Text without symbols comes back unchanged.
    static func format(_ text: String, style: KeyLabelStyle = KeyLabels.style) -> String {
        guard style != .symbols else { return text }
        var out = ""
        var run: [Character] = []
        let chars = Array(text)
        var i = 0
        while i < chars.count {
            let c = chars[i]
            if modifiers.contains(c) {
                run.append(c)
                i += 1
                continue
            }
            if !run.isEmpty {
                out += run.map { name(of: $0, style: style) }.joined(separator: " + ")
                run.removeAll()
                // Skip spaces between the modifiers and what follows, then decide how to join.
                var j = i
                while j < chars.count, chars[j] == " " { j += 1 }
                if j < chars.count, joinsAsKey(chars[j]) {
                    out += " + "
                    i = j
                } else {
                    out += i < chars.count ? " " : ""
                    i = j
                }
                continue
            }
            out += keyName(c, style: style) ?? String(c)
            i += 1
        }
        if !run.isEmpty {
            out += run.map { name(of: $0, style: style) }.joined(separator: " + ")
        }
        return out
    }

    /// A key after a modifier: a capital letter, digit, arrow or key symbol.
    /// A lowercase word ("alone", "albo") or a separator such as ↔ is ordinary text.
    private static func joinsAsKey(_ c: Character) -> Bool {
        if "↔·,".contains(c) { return false }
        if c.isLowercase { return false }
        return true
    }
}
