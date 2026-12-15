import AppKit
import Carbon
import Combine
import SwiftUI

/// Keyboard Manager: remap keys and shortcuts, everywhere or per app, with ready templates
/// such as "Windows → Mac".
@MainActor
final class KeyboardModule: TessellariumModule, ObservableObject {
    let id = "keyboard"
    let name = "Keyboard Manager"
    let symbol = "keyboard.fill"
    var summary: String { L("Przemapuj klawisze i skróty, np. skróty z Windowsa", "Remap keys and shortcuts, e.g. Windows shortcuts") }
    let enabledByDefault = true

    private let store: SettingsStore
    private let engine = KeyboardEngine()
    private var subscriptions: Set<AnyCancellable> = []
    private var activationObserver: NSObjectProtocol?
    private var tapRetry: Task<Void, Never>?
    private var localRecorder: Any?
    private var cache: [String: CompiledRules] = [:]
    private(set) var isRunning = false

    /// The keyboard tap is on and remapping.
    @Published private(set) var isActive = false
    /// Permission is there but macOS refused the tap (Input Monitoring may be missing).
    @Published private(set) var tapFailed = false
    @Published private(set) var frontmostApp: AppRef?

    init(store: SettingsStore) {
        self.store = store
        KeyNames.layoutName = { keyCode in
            MainActor.assumeIsolated { KeyboardLayout.character(for: keyCode) }
        }
    }

    private var settings: KeyboardSettings { store.settings.keyboard }

    // MARK: Lifecycle

    func start() {
        guard !isRunning else { return }
        isRunning = true
        var groups = store.settings.keyboard.groups
        if KeyTemplates.upgrade(&groups) { store.settings.keyboard.groups = groups }
        updateFrontmost(NSWorkspace.shared.frontmostApplication)

        store.$settings
            .map(\.keyboard.groups)
            .removeDuplicates()
            .sink { [weak self] _ in
                // Runs before the new value is stored, so read it on the next turn.
                Task { @MainActor in
                    guard let self else { return }
                    self.cache.removeAll()
                    self.refresh()
                }
            }
            .store(in: &subscriptions)

        Permissions.shared.$isTrusted
            .removeDuplicates()
            .sink { [weak self] _ in
                Task { @MainActor in self?.refresh() }
            }
            .store(in: &subscriptions)

        activationObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] note in
            let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            MainActor.assumeIsolated {
                self?.updateFrontmost(app)
                self?.pushRules()
            }
        }
        refresh()
    }

    func stop() {
        isRunning = false
        subscriptions.removeAll()
        if let activationObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(activationObserver)
        }
        activationObserver = nil
        tapRetry?.cancel()
        engine.stop()
        isActive = false
        tapFailed = false
    }

    func makeSettingsView() -> AnyView {
        AnyView(KeyboardSettingsView(store: store, module: self))
    }

    func makeMenuSection() -> AnyView? {
        AnyView(KeyboardMenuSection(store: store, module: self))
    }

    // MARK: Rules

    private func updateFrontmost(_ app: NSRunningApplication?) {
        guard let app, let bundleID = app.bundleIdentifier, app.processIdentifier != getpid() else { return }
        frontmostApp = AppRef(bundleID: bundleID, name: app.localizedName ?? bundleID)
    }

    private func rules(for bundleID: String?) -> CompiledRules {
        let key = bundleID ?? ""
        if let cached = cache[key] { return cached }
        let compiled = CompiledRules(groups: settings.groups, bundleID: bundleID)
        cache[key] = compiled
        return compiled
    }

    private func pushRules() {
        engine.setRules(rules(for: frontmostApp?.bundleID))
    }

    /// True when at least one rule could do something in some app.
    private var hasWork: Bool {
        settings.groups.contains { group in group.enabled && group.rules.contains(where: \.enabled) }
    }

    /// Starts the tap only when there is something to remap, and stops it otherwise,
    /// so the module costs nothing while it has no rules.
    func refresh() {
        guard isRunning else { return }
        pushRules()
        let wanted = hasWork && Permissions.shared.isTrusted
        if wanted && !engine.isRunning {
            startTapWithRetry()
        } else if !wanted && engine.isRunning {
            tapRetry?.cancel()
            engine.stop()
        }
        if !wanted { tapFailed = false }
        isActive = engine.isRunning
    }

    /// Right after permissions change macOS may refuse the tap for a moment, so keep trying.
    private func startTapWithRetry() {
        tapRetry?.cancel()
        if engine.start() {
            tapFailed = false
            isActive = true
            return
        }
        tapFailed = true
        tapRetry = Task { @MainActor [weak self] in
            for attempt in 1...30 {
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                guard let self, !Task.isCancelled, self.isRunning, self.hasWork, Permissions.shared.isTrusted else { return }
                if self.engine.start() {
                    keyboardLog.info("Keyboard tap started after \(attempt, privacy: .public) retries")
                    self.tapFailed = false
                    self.isActive = true
                    return
                }
            }
        }
    }

    /// Asks for Input Monitoring, which some macOS versions want for keyboard taps.
    func requestInputMonitoring() {
        _ = CGRequestListenEventAccess()
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent") {
            NSWorkspace.shared.open(url)
        }
    }

    // MARK: Editing

    func addTemplate(_ template: KeyTemplate) {
        var groups = store.settings.keyboard.groups
        // A new template goes above other templates but below the user's own rules.
        let index = groups.firstIndex(where: { $0.templateID != KeyboardSettings.customTemplateID }) ?? groups.count
        groups.insert(template.makeGroup(), at: index)
        store.settings.keyboard.groups = groups
    }

    func hasTemplate(_ id: String) -> Bool {
        settings.groups.contains { $0.templateID == id }
    }

    /// Saves a rule. Without a group it goes to "My shortcuts", made on demand at the top.
    func save(rule: KeyRule, in groupID: UUID?) {
        var groups = store.settings.keyboard.groups
        if let groupID, let g = groups.firstIndex(where: { $0.id == groupID }) {
            if let r = groups[g].rules.firstIndex(where: { $0.id == rule.id }) {
                groups[g].rules[r] = rule
            } else {
                groups[g].rules.append(rule)
            }
        } else if let g = groups.firstIndex(where: { $0.templateID == KeyboardSettings.customTemplateID }) {
            groups[g].rules.append(rule)
        } else {
            groups.insert(KeyRuleGroup(name: LocalizedText("Moje skróty", "My shortcuts"),
                                       templateID: KeyboardSettings.customTemplateID,
                                       rules: [rule]), at: 0)
        }
        store.settings.keyboard.groups = groups
    }

    func deleteRule(_ ruleID: UUID, in groupID: UUID) {
        guard let g = store.settings.keyboard.groups.firstIndex(where: { $0.id == groupID }) else { return }
        store.settings.keyboard.groups[g].rules.removeAll { $0.id == ruleID }
    }

    func deleteGroup(_ groupID: UUID) {
        store.settings.keyboard.groups.removeAll { $0.id == groupID }
    }

    func moveGroup(_ groupID: UUID, by offset: Int) {
        var groups = store.settings.keyboard.groups
        guard let from = groups.firstIndex(where: { $0.id == groupID }) else { return }
        let to = min(max(from + offset, 0), groups.count - 1)
        guard to != from else { return }
        groups.swapAt(from, to)
        store.settings.keyboard.groups = groups
    }

    // MARK: Recording

    /// Captures the next key press, system shortcuts included when the tap is running.
    func record(_ handler: @escaping (KeyCombo) -> Void) {
        cancelRecording()
        if engine.isRunning {
            engine.beginRecording { combo in
                MainActor.assumeIsolated { handler(combo) }
            }
            return
        }
        // Without the tap, the settings window can still hear ordinary keys.
        localRecorder = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            let flags = UInt64(event.modifierFlags.rawValue)
            handler(KeyCombo(event.keyCode, KeyModifiers(eventFlags: flags)))
            self?.cancelRecording()
            return nil
        }
    }

    func cancelRecording() {
        engine.cancelRecording()
        if let localRecorder {
            NSEvent.removeMonitor(localRecorder)
        }
        localRecorder = nil
    }
}

/// Names keys after the current keyboard layout, so a German user sees Z where a US user sees Y.
@MainActor
enum KeyboardLayout {
    static func character(for keyCode: UInt16) -> String? {
        guard let source = TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue(),
              let pointer = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData) else { return nil }
        let data = Unmanaged<CFData>.fromOpaque(pointer).takeUnretainedValue() as Data
        var deadKeys: UInt32 = 0
        var length = 0
        var chars = [UniChar](repeating: 0, count: 4)
        let status = data.withUnsafeBytes { raw -> OSStatus in
            guard let layout = raw.bindMemory(to: UCKeyboardLayout.self).baseAddress else { return OSStatus(paramErr) }
            return UCKeyTranslate(layout, keyCode, UInt16(kUCKeyActionDisplay), 0, UInt32(LMGetKbdType()),
                                  OptionBits(kUCKeyTranslateNoDeadKeysBit), &deadKeys, chars.count, &length, &chars)
        }
        guard status == noErr, length > 0 else { return nil }
        let text = String(utf16CodeUnits: chars, count: length).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, text.unicodeScalars.allSatisfy({ !CharacterSet.controlCharacters.contains($0) }) else { return nil }
        return text
    }
}
