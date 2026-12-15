import Foundation

// MARK: - Modifiers

/// The four modifiers a shortcut can use. Stored as a small bit set.
struct KeyModifiers: OptionSet, Codable, Hashable {
    let rawValue: UInt8
    init(rawValue: UInt8) { self.rawValue = rawValue }

    static let control = KeyModifiers(rawValue: 1 << 0)
    static let option = KeyModifiers(rawValue: 1 << 1)
    static let shift = KeyModifiers(rawValue: 1 << 2)
    static let command = KeyModifiers(rawValue: 1 << 3)

    /// Reads the generic modifier bits of a `CGEventFlags` raw value.
    init(eventFlags: UInt64) {
        var m: KeyModifiers = []
        if eventFlags & EventFlagBits.control != 0 { m.insert(.control) }
        if eventFlags & EventFlagBits.option != 0 { m.insert(.option) }
        if eventFlags & EventFlagBits.shift != 0 { m.insert(.shift) }
        if eventFlags & EventFlagBits.command != 0 { m.insert(.command) }
        self = m
    }

    /// Generic `CGEventFlags` bits plus the left-side device bits, so apps that look
    /// at either see a consistent picture.
    var eventFlags: UInt64 {
        var f: UInt64 = 0
        if contains(.control) { f |= EventFlagBits.control | PhysicalModifier.leftControl.deviceBit }
        if contains(.option) { f |= EventFlagBits.option | PhysicalModifier.leftOption.deviceBit }
        if contains(.shift) { f |= EventFlagBits.shift | PhysicalModifier.leftShift.deviceBit }
        if contains(.command) { f |= EventFlagBits.command | PhysicalModifier.leftCommand.deviceBit }
        return f
    }

    /// macOS order: ⌃⌥⇧⌘.
    var symbols: String {
        var s = ""
        if contains(.control) { s += "⌃" }
        if contains(.option) { s += "⌥" }
        if contains(.shift) { s += "⇧" }
        if contains(.command) { s += "⌘" }
        return s
    }
}

/// `CGEventFlags` raw values, kept here so the remapping core needs no CoreGraphics.
enum EventFlagBits {
    static let alphaShift: UInt64 = 0x0001_0000
    static let shift: UInt64 = 0x0002_0000
    static let control: UInt64 = 0x0004_0000
    static let option: UInt64 = 0x0008_0000
    static let command: UInt64 = 0x0010_0000
    static let numericPad: UInt64 = 0x0020_0000
    static let secondaryFn: UInt64 = 0x0080_0000
    static let generic: UInt64 = shift | control | option | command
    static let device: UInt64 = 0x0000_207F
}

/// One modifier key, a side of the keyboard included.
enum PhysicalModifier: CaseIterable, Hashable {
    case leftControl, rightControl, leftOption, rightOption, leftShift, rightShift, leftCommand, rightCommand

    var keyCode: UInt16 {
        switch self {
        case .leftControl: return 59
        case .rightControl: return 62
        case .leftOption: return 58
        case .rightOption: return 61
        case .leftShift: return 56
        case .rightShift: return 60
        case .leftCommand: return 55
        case .rightCommand: return 54
        }
    }

    /// Device-dependent bit (NX_DEVICE…KEYMASK).
    var deviceBit: UInt64 {
        switch self {
        case .leftControl: return 0x0001
        case .rightControl: return 0x2000
        case .leftShift: return 0x0002
        case .rightShift: return 0x0004
        case .leftCommand: return 0x0008
        case .rightCommand: return 0x0010
        case .leftOption: return 0x0020
        case .rightOption: return 0x0040
        }
    }

    var key: RemapModifierKey {
        switch self {
        case .leftControl, .rightControl: return .control
        case .leftOption, .rightOption: return .option
        case .leftShift, .rightShift: return .shift
        case .leftCommand, .rightCommand: return .command
        }
    }

    var isLeft: Bool {
        switch self {
        case .leftControl, .leftOption, .leftShift, .leftCommand: return true
        default: return false
        }
    }

    init?(keyCode: UInt16) {
        guard let m = PhysicalModifier.allCases.first(where: { $0.keyCode == keyCode }) else { return nil }
        self = m
    }

    static func of(_ key: RemapModifierKey, left: Bool) -> PhysicalModifier {
        switch key {
        case .control: return left ? .leftControl : .rightControl
        case .option: return left ? .leftOption : .rightOption
        case .shift: return left ? .leftShift : .rightShift
        case .command: return left ? .leftCommand : .rightCommand
        }
    }
}

/// A modifier regardless of side.
enum RemapModifierKey: String, Codable, CaseIterable, Identifiable {
    case control, option, shift, command

    var id: String { rawValue }

    var flag: KeyModifiers {
        switch self {
        case .control: return .control
        case .option: return .option
        case .shift: return .shift
        case .command: return .command
        }
    }

    var genericBit: UInt64 {
        switch self {
        case .control: return EventFlagBits.control
        case .option: return EventFlagBits.option
        case .shift: return EventFlagBits.shift
        case .command: return EventFlagBits.command
        }
    }

    var symbol: String {
        switch self {
        case .control: return "⌃"
        case .option: return "⌥"
        case .shift: return "⇧"
        case .command: return "⌘"
        }
    }

    var title: String {
        switch self {
        case .control: return "⌃ Control (Ctrl)"
        case .option: return "⌥ Option (Alt)"
        case .shift: return "⇧ Shift"
        case .command: return "⌘ Command (Win)"
        }
    }
}

enum ModifierSide: String, Codable, CaseIterable, Identifiable {
    case both, left, right
    var id: String { rawValue }

    var title: String {
        switch self {
        case .both: return L("Obie strony", "Both sides")
        case .left: return L("Tylko lewe", "Left only")
        case .right: return L("Tylko prawe", "Right only")
        }
    }
}

// MARK: - Shortcuts

/// A key plus the exact set of modifiers held with it.
struct KeyCombo: Codable, Hashable {
    var keyCode: UInt16
    var modifiers: KeyModifiers = []

    init(_ keyCode: UInt16, _ modifiers: KeyModifiers = []) {
        self.keyCode = keyCode
        self.modifiers = modifiers
    }

    var display: String { modifiers.symbols + KeyNames.name(for: keyCode) }
}

/// Text in both UI languages, so template names follow a language switch.
struct LocalizedText: Codable, Hashable {
    var pl: String
    var en: String

    init(_ pl: String, _ en: String) {
        self.pl = pl
        self.en = en
    }

    init(_ both: String) {
        self.pl = both
        self.en = both
    }

    var text: String { KeyLabels.format(L(pl, en)) }
}

// MARK: - Rules

enum KeyRuleKind: Codable, Hashable {
    /// A key or shortcut becomes another one. `to == nil` switches the key off.
    case remap(from: KeyCombo, to: KeyCombo?)
    /// A modifier pressed and released on its own sends a shortcut (e.g. Win → Spotlight).
    case modifierTap(RemapModifierKey, to: KeyCombo)
    /// Two modifier keys trade places everywhere (e.g. ⌃ ↔ ⌘).
    case swap(RemapModifierKey, RemapModifierKey, side: ModifierSide)
    /// `from` + any letter, digit or punctuation key (Shift allowed) acts as `to` + that key,
    /// e.g. Ctrl+R → ⌘R. Keys in `except` are left alone. Exact remaps win over this.
    case shortcutModifier(from: RemapModifierKey, to: RemapModifierKey, except: [UInt16])
}

struct KeyRule: Codable, Hashable, Identifiable {
    var id = UUID()
    var enabled = true
    var kind: KeyRuleKind
    /// Keeps the output's modifiers held until the input's modifiers are released.
    /// Needed for app switchers: ⌥Tab, Tab, Tab… behaves like ⌘Tab, Tab, Tab…
    var holdModifiers = false
    var title: LocalizedText?

    init(_ kind: KeyRuleKind, title: LocalizedText? = nil, holdModifiers: Bool = false) {
        self.kind = kind
        self.title = title
        self.holdModifiers = holdModifiers
    }

    var fromDisplay: String {
        switch kind {
        case let .remap(from, _): return from.display
        case let .modifierTap(key, _): return key.symbol + " " + L("sam", "alone")
        case let .swap(a, _, side): return a.symbol + sideSuffix(side)
        case let .shortcutModifier(from, _, _): return from.symbol + L("Litera/cyfra", "Letter/digit")
        }
    }

    var toDisplay: String {
        switch kind {
        case let .remap(_, to): return to?.display ?? L("wyłączony", "off")
        case let .modifierTap(_, to): return to.display
        case let .swap(_, b, side): return b.symbol + sideSuffix(side)
        case let .shortcutModifier(_, to, _): return to.symbol + L("Ta sama", "Same key")
        }
    }

    private func sideSuffix(_ side: ModifierSide) -> String {
        switch side {
        case .both: return ""
        case .left: return L(" lewy", " left")
        case .right: return L(" prawy", " right")
        }
    }
}

/// An app picked for an exception or an "only here" list.
struct AppRef: Codable, Hashable, Identifiable {
    var bundleID: String
    var name: String
    var id: String { bundleID }
}

/// A named set of rules, usually made from a template. Groups are checked top to bottom.
struct KeyRuleGroup: Codable, Hashable, Identifiable {
    var id = UUID()
    var name: LocalizedText
    var summary: LocalizedText?
    var templateID: String?
    var enabled = true
    var rules: [KeyRule]
    /// The group does nothing in these apps.
    var excludedApps: [AppRef] = []
    /// When not empty, the group works only in these apps.
    var onlyApps: [AppRef] = []
    /// Which version of its template the group was made from (nil = 1), so later
    /// improvements to a template can be added to groups made earlier.
    var templateRevision: Int?

    func applies(to bundleID: String?) -> Bool {
        guard enabled else { return false }
        if let bundleID {
            if excludedApps.contains(where: { $0.bundleID == bundleID }) { return false }
            if !onlyApps.isEmpty { return onlyApps.contains(where: { $0.bundleID == bundleID }) }
            return true
        }
        return onlyApps.isEmpty
    }
}

struct KeyboardSettings: Codable {
    var groups: [KeyRuleGroup] = []

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        groups = (try? c.decodeIfPresent([KeyRuleGroup].self, forKey: .groups)) ?? []
    }

    /// The id of the group that holds rules the user made by hand.
    static let customTemplateID = "custom"
}

// MARK: - Key names

enum KeyCodes {
    static let a: UInt16 = 0, s: UInt16 = 1, d: UInt16 = 2, f: UInt16 = 3, h: UInt16 = 4, g: UInt16 = 5
    static let z: UInt16 = 6, x: UInt16 = 7, c: UInt16 = 8, v: UInt16 = 9, b: UInt16 = 11, q: UInt16 = 12
    static let w: UInt16 = 13, e: UInt16 = 14, r: UInt16 = 15, y: UInt16 = 16, t: UInt16 = 17
    static let one: UInt16 = 18, two: UInt16 = 19, three: UInt16 = 20, four: UInt16 = 21, six: UInt16 = 22, five: UInt16 = 23
    static let o: UInt16 = 31, u: UInt16 = 32, i: UInt16 = 34, p: UInt16 = 35, l: UInt16 = 37, j: UInt16 = 38
    static let k: UInt16 = 40, n: UInt16 = 45, m: UInt16 = 46
    static let returnKey: UInt16 = 36, tab: UInt16 = 48, space: UInt16 = 49, delete: UInt16 = 51, escape: UInt16 = 53
    static let f13: UInt16 = 105, f14: UInt16 = 107, f15: UInt16 = 113, help: UInt16 = 114
    static let home: UInt16 = 115, pageUp: UInt16 = 116, forwardDelete: UInt16 = 117, f4: UInt16 = 118
    static let end: UInt16 = 119, pageDown: UInt16 = 121
    static let left: UInt16 = 123, right: UInt16 = 124, down: UInt16 = 125, up: UInt16 = 126

    static let arrows: Set<UInt16> = [left, right, down, up]
    /// Letters, digits and punctuation on the main block (not Return, Tab, Space or Delete).
    static let typing: Set<UInt16> = Set((0 as UInt16)...47).subtracting([36]).union([50])
    static let navigation: Set<UInt16> = [home, end, pageUp, pageDown, forwardDelete, help]
    static let functionKeys: Set<UInt16> = [122, 120, 99, 118, 96, 97, 98, 100, 101, 109, 103, 111, 105, 107, 113, 106, 64, 79, 80, 90]

    /// Flags macOS itself puts on these keys (arrows are "numeric pad" + fn, navigation keys fn).
    static func intrinsicFlags(for keyCode: UInt16) -> UInt64 {
        if arrows.contains(keyCode) { return EventFlagBits.numericPad | EventFlagBits.secondaryFn }
        if navigation.contains(keyCode) || functionKeys.contains(keyCode) { return EventFlagBits.secondaryFn }
        return 0
    }
}

enum KeyNames {
    private static let special: [UInt16: String] = [
        36: "↩", 48: "⇥", 51: "⌫", 53: "Esc", 76: "⌤",
        115: "Home", 119: "End", 116: "PgUp", 121: "PgDn", 117: "⌦", 114: "Insert",
        123: "←", 124: "→", 125: "↓", 126: "↑",
        122: "F1", 120: "F2", 99: "F3", 118: "F4", 96: "F5", 97: "F6", 98: "F7", 100: "F8",
        101: "F9", 109: "F10", 103: "F11", 111: "F12", 105: "F13 (PrtSc)", 107: "F14", 113: "F15",
        106: "F16", 64: "F17", 79: "F18", 80: "F19", 90: "F20",
        55: "⌘", 58: "⌥", 59: "⌃", 56: "⇧", 57: "⇪", 63: "fn",
        71: "Clear", 65: "num .", 67: "num *", 69: "num +", 75: "num /", 78: "num -", 81: "num =",
        82: "num 0", 83: "num 1", 84: "num 2", 85: "num 3", 86: "num 4", 87: "num 5", 88: "num 6",
        89: "num 7", 91: "num 8", 92: "num 9",
    ]

    /// US ANSI fallback for printable keys.
    private static let ansi: [UInt16: String] = [
        0: "A", 1: "S", 2: "D", 3: "F", 4: "H", 5: "G", 6: "Z", 7: "X", 8: "C", 9: "V", 10: "§", 11: "B",
        12: "Q", 13: "W", 14: "E", 15: "R", 16: "Y", 17: "T", 18: "1", 19: "2", 20: "3", 21: "4", 22: "6",
        23: "5", 24: "=", 25: "9", 26: "7", 27: "-", 28: "8", 29: "0", 30: "]", 31: "O", 32: "U", 33: "[",
        34: "I", 35: "P", 37: "L", 38: "J", 39: "'", 40: "K", 41: ";", 42: "\\", 43: ",", 44: "/", 45: "N",
        46: "M", 47: ".", 50: "`",
    ]

    /// Set by the app to translate with the current keyboard layout (e.g. Y/Z on QWERTZ).
    nonisolated(unsafe) static var layoutName: ((UInt16) -> String?)?

    static func name(for keyCode: UInt16) -> String {
        switch keyCode {
        case 49: return L("Spacja", "Space")
        case 54: return L("prawy ⌘", "right ⌘")
        case 61: return L("prawy ⌥", "right ⌥")
        case 62: return L("prawy ⌃", "right ⌃")
        case 60: return L("prawy ⇧", "right ⇧")
        default: break
        }
        if let s = special[keyCode] { return s }
        if let s = layoutName?(keyCode), !s.isEmpty { return s.uppercased() }
        return ansi[keyCode] ?? "#\(keyCode)"
    }
}
