import Foundation

/// Ready-made rule sets. Adding one copies its rules into the user's settings,
/// where every rule can then be switched off or deleted.
struct KeyTemplate: Identifiable {
    let id: String
    let name: LocalizedText
    let summary: LocalizedText
    let symbol: String
    let rules: [KeyRule]
    let excludedApps: [AppRef]
    var revision = 1

    init(id: String, name: LocalizedText, summary: LocalizedText, symbol: String,
         rules: [KeyRule], revision: Int = 1, excludedApps: [AppRef]) {
        self.id = id
        self.name = name
        self.summary = summary
        self.symbol = symbol
        self.rules = rules
        self.revision = revision
        self.excludedApps = excludedApps
    }

    func makeGroup() -> KeyRuleGroup {
        var group = KeyRuleGroup(name: name, summary: summary, templateID: id, rules: rules.map { rule in
            var copy = rule
            copy.id = UUID()
            return copy
        }, excludedApps: excludedApps)
        group.templateRevision = revision
        return group
    }
}

enum KeyTemplates {
    static var all: [KeyTemplate] { [windowsToMac, ctrlCommandSwap, pcKeyboard, textNavigation] }

    static func template(id: String) -> KeyTemplate? {
        all.first { $0.id == id }
    }

    // MARK: Apps that should keep the Mac layout

    /// Terminals: ⌃C, ⌃A, ⌃W… mean something else there.
    static let terminals: [AppRef] = [
        AppRef(bundleID: "com.apple.Terminal", name: "Terminal"),
        AppRef(bundleID: "com.googlecode.iterm2", name: "iTerm2"),
        AppRef(bundleID: "com.mitchellh.ghostty", name: "Ghostty"),
        AppRef(bundleID: "dev.warp.Warp-Stable", name: "Warp"),
        AppRef(bundleID: "net.kovidgoyal.kitty", name: "kitty"),
        AppRef(bundleID: "org.alacritty", name: "Alacritty"),
        AppRef(bundleID: "com.github.wez.wezterm", name: "WezTerm"),
    ]

    /// Virtual machines and remote desktops translate keys for the guest themselves.
    static let virtualMachines: [AppRef] = [
        AppRef(bundleID: "com.parallels.desktop.console", name: "Parallels Desktop"),
        AppRef(bundleID: "com.vmware.fusion", name: "VMware Fusion"),
        AppRef(bundleID: "com.utmapp.UTM", name: "UTM"),
        AppRef(bundleID: "com.microsoft.rdc.macos", name: "Windows App"),
    ]

    // MARK: Helpers

    private static func remap(_ from: KeyCombo, _ to: KeyCombo?, _ pl: String, _ en: String, hold: Bool = false) -> KeyRule {
        KeyRule(.remap(from: from, to: to), title: LocalizedText(pl, en), holdModifiers: hold)
    }

    /// Ctrl + any letter or digit acts as ⌘ (Ctrl+R reloads, Ctrl+Shift+N opens a private window…).
    /// Except H and Q: ⌘H hides and ⌘Q quits the app, which Ctrl+H / Ctrl+Q never do on Windows.
    static var ctrlLettersAsCommand: KeyRule {
        KeyRule(.shortcutModifier(from: .control, to: .command, except: [KeyCodes.h, KeyCodes.q]),
                title: LocalizedText("Ctrl + litera działa jak Cmd (C, V, X, Z, A, S, F, R, T, W, N, L…)",
                                     "Ctrl + letter works as Cmd (C, V, X, Z, A, S, F, R, T, W, N, L…)"))
    }

    /// Adds later template improvements to groups the user made from an older version.
    /// Returns true when something changed.
    @discardableResult
    static func upgrade(_ groups: inout [KeyRuleGroup]) -> Bool {
        var changed = false
        for i in groups.indices where groups[i].templateID == windowsToMac.id && (groups[i].templateRevision ?? 1) < 2 {
            let hasGeneral = groups[i].rules.contains { rule in
                if case .shortcutModifier = rule.kind { return true }
                return false
            }
            if !hasGeneral { groups[i].rules.insert(ctrlLettersAsCommand, at: 0) }
            groups[i].templateRevision = 2
            changed = true
        }
        return changed
    }

    /// Home/End, ⌃←/→ and ⌃⌫ behave as on Windows.
    private static var textNavigationRules: [KeyRule] {
        let k = KeyCodes.self
        return [
            remap(KeyCombo(k.home), KeyCombo(k.left, .command), "Home: początek linii", "Home: start of line"),
            remap(KeyCombo(k.end), KeyCombo(k.right, .command), "End: koniec linii", "End: end of line"),
            remap(KeyCombo(k.home, .shift), KeyCombo(k.left, [.command, .shift]), "Zaznacz do początku linii", "Select to start of line"),
            remap(KeyCombo(k.end, .shift), KeyCombo(k.right, [.command, .shift]), "Zaznacz do końca linii", "Select to end of line"),
            remap(KeyCombo(k.home, .control), KeyCombo(k.up, .command), "Początek dokumentu", "Start of document"),
            remap(KeyCombo(k.end, .control), KeyCombo(k.down, .command), "Koniec dokumentu", "End of document"),
            remap(KeyCombo(k.home, [.control, .shift]), KeyCombo(k.up, [.command, .shift]), "Zaznacz do początku dokumentu", "Select to start of document"),
            remap(KeyCombo(k.end, [.control, .shift]), KeyCombo(k.down, [.command, .shift]), "Zaznacz do końca dokumentu", "Select to end of document"),
            remap(KeyCombo(k.left, .control), KeyCombo(k.left, .option), "Słowo w lewo", "Word left"),
            remap(KeyCombo(k.right, .control), KeyCombo(k.right, .option), "Słowo w prawo", "Word right"),
            remap(KeyCombo(k.left, [.control, .shift]), KeyCombo(k.left, [.option, .shift]), "Zaznacz słowo w lewo", "Select word left"),
            remap(KeyCombo(k.right, [.control, .shift]), KeyCombo(k.right, [.option, .shift]), "Zaznacz słowo w prawo", "Select word right"),
            remap(KeyCombo(k.delete, .control), KeyCombo(k.delete, .option), "Usuń słowo w lewo", "Delete word left"),
            remap(KeyCombo(k.forwardDelete, .control), KeyCombo(k.forwardDelete, .option), "Usuń słowo w prawo", "Delete word right"),
        ]
    }

    // MARK: Templates

    static var windowsToMac: KeyTemplate {
        let k = KeyCodes.self
        var rules: [KeyRule] = [
            ctrlLettersAsCommand,
            remap(KeyCombo(k.y, .control), KeyCombo(k.z, [.command, .shift]), "Ctrl+Y: ponów", "Ctrl+Y: redo"),
        ]
        rules += textNavigationRules
        rules += [
            remap(KeyCombo(k.tab, .option), KeyCombo(k.tab, .command), "Alt+Tab: przełączanie aplikacji", "Alt+Tab: switch apps", hold: true),
            remap(KeyCombo(k.tab, [.option, .shift]), KeyCombo(k.tab, [.command, .shift]), "Alt+Shift+Tab: wstecz", "Alt+Shift+Tab: back", hold: true),
            remap(KeyCombo(k.f4, .option), KeyCombo(k.w, .command), "Alt+F4: zamknij okno", "Alt+F4: close window"),
            KeyRule(.modifierTap(.command, to: KeyCombo(k.space, .command)), title: LocalizedText("Klawisz Win: Spotlight", "Win key: Spotlight")),
            remap(KeyCombo(k.f13), KeyCombo(k.five, [.command, .shift]), "Print Screen: narzędzie zrzutów", "Print Screen: screenshot tool"),
            remap(KeyCombo(k.s, [.command, .shift]), KeyCombo(k.four, [.control, .command, .shift]), "Win+Shift+S: wycinek do schowka", "Win+Shift+S: snip to clipboard"),
        ]
        return KeyTemplate(
            id: "windows-to-mac",
            name: LocalizedText("Windows → Mac", "Windows → Mac"),
            summary: LocalizedText(
                "Skróty jak na Windowsie: Ctrl+C/V/X/Z, Home/End, Ctrl+strzałki, Alt+Tab, Alt+F4, Win i Print Screen. Terminale i maszyny wirtualne zostają po macowemu.",
                "Shortcuts as on Windows: Ctrl+C/V/X/Z, Home/End, Ctrl+arrows, Alt+Tab, Alt+F4, Win and Print Screen. Terminals and virtual machines keep the Mac layout."),
            symbol: "pc",
            rules: rules,
            revision: 2,
            excludedApps: terminals + virtualMachines
        )
    }

    static var ctrlCommandSwap: KeyTemplate {
        KeyTemplate(
            id: "ctrl-command-swap",
            name: LocalizedText("Zamiana ⌃ i ⌘", "Swap ⌃ and ⌘"),
            summary: LocalizedText(
                "Control i Command zamieniają się miejscami wszędzie, także przy klikaniu. Najprostszy sposób, by Ctrl działał jak na PC.",
                "Control and Command trade places everywhere, clicks included. The simplest way to make Ctrl work as on a PC."),
            symbol: "arrow.left.arrow.right",
            rules: [KeyRule(.swap(.control, .command, side: .both), title: LocalizedText("⌃ ↔ ⌘"))],
            excludedApps: virtualMachines
        )
    }

    static var pcKeyboard: KeyTemplate {
        KeyTemplate(
            id: "pc-keyboard",
            name: LocalizedText("Klawiatura PC przy Macu", "PC keyboard on a Mac"),
            summary: LocalizedText(
                "Lewe Alt i Win zamieniają się miejscami, więc ⌘ jest tuż przy spacji jak na klawiaturze Maca. Prawy Alt (AltGr) zostaje, więc ą, ę, ś piszesz jak dotąd.",
                "Left Alt and Win trade places, so ⌘ sits next to the space bar as on a Mac keyboard. Right Alt (AltGr) stays, so accented letters type as before."),
            symbol: "keyboard",
            rules: [KeyRule(.swap(.option, .command, side: .left), title: LocalizedText("Lewy Alt ↔ Win", "Left Alt ↔ Win"))],
            excludedApps: virtualMachines
        )
    }

    static var textNavigation: KeyTemplate {
        KeyTemplate(
            id: "text-navigation",
            name: LocalizedText("Programista: nawigacja w tekście", "Developer: text navigation"),
            summary: LocalizedText(
                "Tylko poruszanie się po tekście jak na PC: Home/End, Ctrl+Home/End, Ctrl+strzałki i Ctrl+Backspace. Skróty ⌘ zostają macowe.",
                "Only PC-style text movement: Home/End, Ctrl+Home/End, Ctrl+arrows and Ctrl+Backspace. ⌘ shortcuts stay as on a Mac."),
            symbol: "chevron.left.forwardslash.chevron.right",
            rules: textNavigationRules,
            excludedApps: terminals + virtualMachines
        )
    }

    /// Ready-made outputs for the rule editor, so system shortcuts that can't be typed
    /// into the recorder (⌘Space, ⌘Tab) are still one click away.
    static var commonActions: [KeyPreset] {
        let k = KeyCodes.self
        return [
            KeyPreset(title: L("Spotlight", "Spotlight"), combo: KeyCombo(k.space, .command)),
            KeyPreset(title: L("Przełącznik aplikacji", "App switcher"), combo: KeyCombo(k.tab, .command)),
            KeyPreset(title: L("Mission Control", "Mission Control"), combo: KeyCombo(k.up, .control)),
            KeyPreset(title: L("Zrzut ekranu: narzędzie", "Screenshot tool"), combo: KeyCombo(k.five, [.command, .shift])),
            KeyPreset(title: L("Zrzut fragmentu do schowka", "Snip to clipboard"), combo: KeyCombo(k.four, [.control, .command, .shift])),
            KeyPreset(title: L("Zamknij okno", "Close window"), combo: KeyCombo(k.w, .command)),
            KeyPreset(title: L("Zakończ aplikację", "Quit app"), combo: KeyCombo(k.q, .command)),
            KeyPreset(title: L("Blokada ekranu", "Lock screen"), combo: KeyCombo(k.q, [.control, .command])),
            KeyPreset(title: L("Początek linii", "Start of line"), combo: KeyCombo(k.left, .command)),
            KeyPreset(title: L("Koniec linii", "End of line"), combo: KeyCombo(k.right, .command)),
            KeyPreset(title: L("Escape", "Escape"), combo: KeyCombo(k.escape)),
            KeyPreset(title: L("Usuń do przodu", "Forward delete"), combo: KeyCombo(k.forwardDelete)),
        ]
    }
}

/// A named shortcut offered in the rule editor.
struct KeyPreset: Identifiable {
    let title: String
    let combo: KeyCombo
    var id: String { title }
}
