import XCTest
@testable import Tessellarium

final class KeyboardRemapTests: XCTestCase {
    private let k = KeyCodes.self

    private func core(_ templates: [KeyTemplate], app: String? = "com.example.editor") -> RemapCore {
        RemapCore(rules: CompiledRules(groups: templates.map { $0.makeGroup() }, bundleID: app))
    }

    private func down(_ key: UInt16, _ mods: KeyModifiers = [], time: TimeInterval = 0) -> KeyInput {
        KeyInput(kind: .keyDown, keyCode: key, flags: mods.eventFlags, time: time)
    }

    private func up(_ key: UInt16, _ mods: KeyModifiers = [], time: TimeInterval = 0) -> KeyInput {
        KeyInput(kind: .keyUp, keyCode: key, flags: mods.eventFlags, time: time)
    }

    private func modifier(_ m: PhysicalModifier, down isDown: Bool, others: KeyModifiers = [], time: TimeInterval = 0) -> KeyInput {
        var flags = others.eventFlags
        if isDown { flags |= m.key.genericBit | m.deviceBit }
        return KeyInput(kind: .flagsChanged, keyCode: m.keyCode, flags: flags, time: time)
    }

    private func replaced(_ r: RemapResult) -> SyntheticKey? {
        if case let .replace(key) = r.disposition { return key }
        return nil
    }

    // MARK: Windows → Mac

    func testCtrlCBecomesCommandC() {
        var c = core([KeyTemplates.windowsToMac])
        let r = c.process(down(k.c, .control))
        XCTAssertEqual(replaced(r)?.keyCode, k.c)
        XCTAssertEqual(KeyModifiers(eventFlags: replaced(r)!.flags), .command)
        // The key-up goes out as the same remapped key even if Ctrl was released first.
        let u = c.process(up(k.c))
        XCTAssertEqual(replaced(u)?.kind, .up)
        XCTAssertEqual(KeyModifiers(eventFlags: replaced(u)!.flags), .command)
    }

    func testPlainKeysAndOtherShortcutsPassThrough() {
        var c = core([KeyTemplates.windowsToMac])
        XCTAssertEqual(c.process(down(k.c)), .pass)
        XCTAssertEqual(c.process(down(k.c, .command)), .pass)
        // Zones shortcuts (⌃⌥ + arrows) must not be caught by ⌃← → ⌥←.
        XCTAssertEqual(c.process(down(k.left, [.control, .option])), .pass)
    }

    func testHomeEndAndWordJumps() {
        var c = core([KeyTemplates.windowsToMac])
        let home = replaced(c.process(down(k.home)))!
        XCTAssertEqual(home.keyCode, k.left)
        XCTAssertEqual(KeyModifiers(eventFlags: home.flags), .command)
        XCTAssertNotEqual(home.flags & EventFlagBits.numericPad, 0, "arrows carry the numeric pad flag")

        let word = replaced(c.process(down(k.right, [.control, .shift])))!
        XCTAssertEqual(word.keyCode, k.right)
        XCTAssertEqual(KeyModifiers(eventFlags: word.flags), [.option, .shift])

        let deleteWord = replaced(c.process(down(k.delete, .control)))!
        XCTAssertEqual(KeyModifiers(eventFlags: deleteWord.flags), .option)
    }

    func testRedoAndAltF4() {
        var c = core([KeyTemplates.windowsToMac])
        let redo = replaced(c.process(down(k.y, .control)))!
        XCTAssertEqual(redo.keyCode, k.z)
        XCTAssertEqual(KeyModifiers(eventFlags: redo.flags), [.command, .shift])
        let close = replaced(c.process(down(k.f4, .option)))!
        XCTAssertEqual(close.keyCode, k.w)
        XCTAssertEqual(KeyModifiers(eventFlags: close.flags), .command)
    }

    func testAltTabHoldsCommandUntilAltIsReleased() {
        var c = core([KeyTemplates.windowsToMac])
        XCTAssertEqual(c.process(modifier(.leftOption, down: true)), .pass)

        // First Tab: press ⌘, then ⌘Tab, and swallow the original.
        let first = c.process(down(k.tab, .option))
        XCTAssertEqual(first.disposition, .drop)
        XCTAssertEqual(first.post.count, 2)
        XCTAssertEqual(first.post[0].kind, .flags)
        XCTAssertEqual(first.post[0].keyCode, PhysicalModifier.leftCommand.keyCode)
        XCTAssertEqual(first.post[1].keyCode, k.tab)
        XCTAssertTrue(c.isLatched)
        _ = c.process(up(k.tab, .option))

        // More Tabs, also with Shift, stay ⌘Tab / ⌘⇧Tab.
        let second = replaced(c.process(down(k.tab, .option)))!
        XCTAssertEqual(KeyModifiers(eventFlags: second.flags), .command)
        _ = c.process(modifier(.leftShift, down: true, others: .option))
        let back = replaced(c.process(down(k.tab, [.option, .shift])))!
        XCTAssertEqual(KeyModifiers(eventFlags: back.flags), [.command, .shift])
        _ = c.process(modifier(.leftShift, down: false, others: .option))

        // Releasing Alt releases ⌘ first, then lets the Alt release through.
        let release = c.process(modifier(.leftOption, down: false))
        XCTAssertEqual(release.disposition, .drop)
        XCTAssertEqual(release.post.map(\.keyCode), [PhysicalModifier.leftCommand.keyCode, PhysicalModifier.leftOption.keyCode])
        XCTAssertEqual(KeyModifiers(eventFlags: release.post[0].flags), [])
        XCTAssertFalse(c.isLatched)
    }

    func testWinKeyAloneOpensSpotlight() {
        var c = core([KeyTemplates.windowsToMac])
        _ = c.process(modifier(.leftCommand, down: true, time: 1.0))
        let r = c.process(modifier(.leftCommand, down: false, time: 1.2))
        XCTAssertEqual(r.disposition, .pass)
        XCTAssertTrue(r.postLater.contains { $0.kind == .down && $0.keyCode == k.space && KeyModifiers(eventFlags: $0.flags) == .command })
    }

    func testWinKeyWithAnotherKeyOrClickOrTooLongDoesNothing() {
        var c = core([KeyTemplates.windowsToMac])
        _ = c.process(modifier(.leftCommand, down: true, time: 1.0))
        _ = c.process(down(k.c, .command, time: 1.1))
        XCTAssertTrue(c.process(modifier(.leftCommand, down: false, time: 1.2)).postLater.isEmpty)

        _ = c.process(modifier(.leftCommand, down: true, time: 2.0))
        _ = c.process(KeyInput(kind: .mouse, flags: KeyModifiers.command.eventFlags, time: 2.1))
        XCTAssertTrue(c.process(modifier(.leftCommand, down: false, time: 2.2)).postLater.isEmpty)

        _ = c.process(modifier(.leftCommand, down: true, time: 3.0))
        XCTAssertTrue(c.process(modifier(.leftCommand, down: false, time: 4.0)).postLater.isEmpty)
    }

    func testTerminalKeepsMacShortcuts() {
        var c = core([KeyTemplates.windowsToMac], app: "com.apple.Terminal")
        XCTAssertEqual(c.process(down(k.c, .control)), .pass)
        XCTAssertTrue(c.rules.isEmpty)
    }

    // MARK: Swaps

    func testCtrlCommandSwap() {
        var c = core([KeyTemplates.ctrlCommandSwap])
        let r = replaced(c.process(down(k.c, .control)))!
        XCTAssertEqual(KeyModifiers(eventFlags: r.flags), .command)

        let ctrlDown = c.process(modifier(.leftControl, down: true))
        guard case let .setModifier(code, flags) = ctrlDown.disposition else { return XCTFail("expected a modifier rewrite") }
        XCTAssertEqual(code, PhysicalModifier.leftCommand.keyCode)
        XCTAssertEqual(flags & PhysicalModifier.leftCommand.deviceBit, PhysicalModifier.leftCommand.deviceBit)
        XCTAssertEqual(KeyModifiers(eventFlags: flags), .command)

        // Clicks too: ⌃-click becomes ⌘-click.
        let click = c.process(KeyInput(kind: .mouse, flags: KeyModifiers.control.eventFlags))
        guard case let .setFlags(clickFlags) = click.disposition else { return XCTFail("expected new flags") }
        XCTAssertEqual(KeyModifiers(eventFlags: clickFlags), .command)
    }

    func testPCKeyboardSwapsOnlyLeftAltAndKeepsAltGr() {
        var c = core([KeyTemplates.pcKeyboard])
        let leftAlt = KeyInput(kind: .keyDown, keyCode: k.a,
                               flags: EventFlagBits.option | PhysicalModifier.leftOption.deviceBit)
        XCTAssertEqual(KeyModifiers(eventFlags: replaced(c.process(leftAlt))!.flags), .command)

        // Right Alt + A still types "ą" on the Polish layout.
        let altGr = KeyInput(kind: .keyDown, keyCode: k.a,
                             flags: EventFlagBits.option | PhysicalModifier.rightOption.deviceBit)
        XCTAssertEqual(c.process(altGr), .pass)
    }

    func testRulesMatchPhysicalKeysBeforeSwaps() {
        // Windows rules first, then the PC keyboard swap: Alt+Tab still works and Ctrl+C is ⌘C.
        var c = core([KeyTemplates.windowsToMac, KeyTemplates.pcKeyboard])
        XCTAssertEqual(c.process(down(k.tab, .option)).disposition, .drop)
        _ = c.process(modifier(.leftOption, down: false))
        let copy = replaced(c.process(down(k.c, .control)))!
        XCTAssertEqual(KeyModifiers(eventFlags: copy.flags), .command)
    }

    // MARK: Custom rules and groups

    func testDisabledKeyIsSwallowedBothWays() {
        let group = KeyRuleGroup(name: LocalizedText("x"), rules: [KeyRule(.remap(from: KeyCombo(k.help), to: nil))])
        var c = RemapCore(rules: CompiledRules(groups: [group], bundleID: nil))
        XCTAssertEqual(c.process(down(k.help)).disposition, .drop)
        XCTAssertEqual(c.process(up(k.help)).disposition, .drop)
    }

    func testFirstGroupWinsAndDisabledThingsAreIgnored() {
        let mine = KeyRuleGroup(name: LocalizedText("mine"), rules: [KeyRule(.remap(from: KeyCombo(k.c, .control), to: KeyCombo(k.escape)))])
        var off = mine
        off.id = UUID()
        off.enabled = false
        var c = RemapCore(rules: CompiledRules(groups: [mine, KeyTemplates.windowsToMac.makeGroup()], bundleID: nil))
        XCTAssertEqual(replaced(c.process(down(k.c, .control)))?.keyCode, k.escape)

        var ruleOff = KeyTemplates.windowsToMac.makeGroup()
        for i in ruleOff.rules.indices { ruleOff.rules[i].enabled = false }
        XCTAssertTrue(CompiledRules(groups: [off, ruleOff], bundleID: nil).isEmpty)
    }

    func testOnlyAppsLimitsAGroup() {
        var group = KeyTemplates.textNavigation.makeGroup()
        group.onlyApps = [AppRef(bundleID: "com.microsoft.VSCode", name: "VS Code")]
        XCTAssertFalse(CompiledRules(groups: [group], bundleID: "com.microsoft.VSCode").isEmpty)
        XCTAssertTrue(CompiledRules(groups: [group], bundleID: "com.apple.Safari").isEmpty)
    }

    func testSettingsRoundTripAndOldFilesStillLoad() throws {
        var settings = AppSettings()
        settings.keyboard.groups = KeyTemplates.all.map { $0.makeGroup() }
        let data = try JSONEncoder().encode(settings)
        let back = try JSONDecoder().decode(AppSettings.self, from: data)
        XCTAssertEqual(back.keyboard.groups, settings.keyboard.groups)

        // A settings file from 1.0.0 has no keyboard section.
        let old = try JSONDecoder().decode(AppSettings.self, from: Data(#"{"language":"pl"}"#.utf8))
        XCTAssertTrue(old.keyboard.groups.isEmpty)
    }

    func testEveryTemplateRuleIsUniqueAndNamed() {
        for template in KeyTemplates.all {
            var seen = Set<KeyCombo>()
            for rule in template.rules {
                XCTAssertNotNil(rule.title, template.id)
                if case let .remap(from, _) = rule.kind {
                    XCTAssertTrue(seen.insert(from).inserted, "\(template.id) maps \(from.display) twice")
                }
            }
        }
    }

    func testProcessingIsFast() {
        var c = core([KeyTemplates.windowsToMac, KeyTemplates.pcKeyboard])
        let events = [down(k.c, .control), up(k.c), down(k.a), up(k.a), down(k.home), up(k.home)]
        let start = Date()
        for i in 0..<100_000 { _ = c.process(events[i % events.count]) }
        // Far below a millisecond per key press even on a slow machine.
        XCTAssertLessThan(Date().timeIntervalSince(start), 1.0)
    }

    // MARK: Ctrl + any letter

    func testCtrlAnyLetterWorksAsCommand() {
        var c = core([KeyTemplates.windowsToMac])
        let reload = replaced(c.process(down(k.r, .control)))!
        XCTAssertEqual(reload.keyCode, k.r)
        XCTAssertEqual(KeyModifiers(eventFlags: reload.flags), .command)
        XCTAssertEqual(KeyModifiers(eventFlags: replaced(c.process(up(k.r)))!.flags), .command)

        let privateWindow = replaced(c.process(down(k.n, [.control, .shift])))!
        XCTAssertEqual(KeyModifiers(eventFlags: privateWindow.flags), [.command, .shift])

        // Exact rules still win: Ctrl+Y is redo (⌘⇧Z), not ⌘Y.
        let redo = replaced(c.process(down(k.y, .control)))!
        XCTAssertEqual(redo.keyCode, k.z)
    }

    func testCtrlLetterLeavesOtherShortcutsAlone() {
        var c = core([KeyTemplates.windowsToMac])
        XCTAssertEqual(c.process(down(k.h, .control)), .pass, "⌘H would hide the app")
        XCTAssertEqual(c.process(down(k.q, .control)), .pass, "⌘Q would quit the app")
        XCTAssertEqual(c.process(down(k.e, [.control, .option])), .pass, "Zones ⌃⌥E")
        XCTAssertEqual(c.process(down(k.one, [.control, .option])), .pass, "Zones ⌃⌥1")
        XCTAssertEqual(c.process(down(k.tab, .control)), .pass, "Ctrl+Tab switches tabs already")
        XCTAssertEqual(c.process(down(k.space, .control)), .pass)
    }

    func testOldWindowsGroupsGetTheNewRule() {
        var old = KeyTemplates.windowsToMac.makeGroup()
        old.rules.removeAll { if case .shortcutModifier = $0.kind { return true }; return false }
        old.templateRevision = nil
        var groups = [old, KeyTemplates.pcKeyboard.makeGroup()]
        XCTAssertTrue(KeyTemplates.upgrade(&groups))
        XCTAssertEqual(groups[0].templateRevision, 2)
        XCTAssertTrue(groups[0].rules.contains { if case .shortcutModifier = $0.kind { return true }; return false })
        XCTAssertEqual(groups[1], KeyTemplates.pcKeyboard.makeGroup().withID(groups[1].id))
        // Once upgraded, a rule the user deleted is not added back.
        groups[0].rules.removeFirst()
        XCTAssertFalse(KeyTemplates.upgrade(&groups))
    }
}

private extension KeyRuleGroup {
    func withID(_ id: UUID) -> KeyRuleGroup {
        var copy = self
        copy.id = id
        return copy
    }
}
