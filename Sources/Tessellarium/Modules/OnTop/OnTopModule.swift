import AppKit
import ApplicationServices
import Carbon
import Combine
import SwiftUI

/// The window number behind an Accessibility window. Private, but stable for years and used
/// by most Mac window managers; it is the only link between AX windows and window-server windows.
@_silgen_name("_AXUIElementGetWindow")
private func _AXUIElementGetWindow(_ element: AXUIElement, _ id: UnsafeMutablePointer<CGWindowID>) -> AXError

private func windowID(of element: AXUIElement) -> CGWindowID? {
    var id: CGWindowID = 0
    guard _AXUIElementGetWindow(element, &id) == .success, id != 0 else { return nil }
    return id
}

/// Always On Top: pin any window above the others with one shortcut.
@MainActor
final class OnTopModule: TessellariumModule, ObservableObject {
    let id = "ontop"
    let name = "Always On Top"
    let symbol = "pin.fill"
    var summary: String { KeyLabels.format(L("Przypnij okno nad innymi: ⌃⌥T, podgląd na żywo: ⌃⌥⇧T",
                                             "Pin a window above others: ⌃⌥T, live preview: ⌃⌥⇧T")) }
    let enabledByDefault = true

    struct Pinned: Identifiable {
        let id: CGWindowID
        let element: AXUIElement
        let pid: pid_t
        let appName: String
        let title: String
    }

    private let store: SettingsStore
    private var list = PinList<CGWindowID>()
    private var windows: [CGWindowID: Pinned] = [:]
    private var borders: [CGWindowID: PinBorderWindow] = [:]
    private var previews: [CGWindowID: LivePreview] = [:]
    private var observers: [pid_t: AXObserver] = [:]
    private var activationObserver: NSObjectProtocol?
    private var timer: Timer?
    private var subscription: AnyCancellable?
    private var pendingRaise: DispatchWorkItem?
    private(set) var isRunning = false

    /// Shown in the menu and settings.
    struct PinItem: Identifiable {
        let pin: Pinned
        let mode: PinMode
        var id: CGWindowID { pin.id }
    }

    @Published private(set) var pins: [PinItem] = []
    @Published var lastMessage: String?

    init(store: SettingsStore) {
        self.store = store
    }

    var settings: OnTopSettings { store.settings.onTop }

    // MARK: Lifecycle

    func start() {
        guard !isRunning else { return }
        isRunning = true
        registerHotkeys()
        subscription = store.$settings.map(\.onTop).removeDuplicates().sink { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.registerHotkeys()
                self.refreshBorders()
                for preview in self.previews.values { preview.setOpacity(self.settings.previewOpacity) }
            }
        }
        activationObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.scheduleRaise() }
        }
    }

    func stop() {
        isRunning = false
        HotKeyCenter.shared.unregister(owner: id)
        subscription = nil
        if let activationObserver { NSWorkspace.shared.notificationCenter.removeObserver(activationObserver) }
        activationObserver = nil
        for key in list.entries.map(\.key) { unpin(key) }
        timer?.invalidate()
        timer = nil
    }

    func makeSettingsView() -> AnyView {
        AnyView(OnTopSettingsView(store: store, module: self))
    }

    func makeMenuSection() -> AnyView? {
        AnyView(OnTopMenuSection(module: self))
    }

    private func registerHotkeys() {
        let center = HotKeyCenter.shared
        center.unregister(owner: id)
        guard isRunning, settings.hotkeysEnabled else { return }
        center.register(owner: id, keyCode: kVK_ANSI_T, modifiers: controlKey | optionKey) { [weak self] in
            self?.toggleFocused(mode: .raise)
        }
        center.register(owner: id, keyCode: kVK_ANSI_T, modifiers: controlKey | optionKey | shiftKey) { [weak self] in
            self?.toggleFocused(mode: .preview)
        }
    }

    // MARK: Pinning

    /// Pins or unpins the focused window of the frontmost app.
    func toggleFocused(mode: PinMode) {
        guard isRunning else { return }
        guard Permissions.shared.isTrusted else {
            lastMessage = L("Najpierw nadaj uprawnienie Dostępności.", "Grant the Accessibility permission first.")
            return
        }
        guard let app = NSWorkspace.shared.frontmostApplication, app.processIdentifier != getpid(),
              let element = AX.focusedWindow(pid: app.processIdentifier),
              let wid = windowID(of: element) else {
            NSSound.beep()
            return
        }
        let title = (AX.copy(element, kAXTitleAttribute) as? String) ?? ""
        windows[wid] = Pinned(id: wid, element: element, pid: app.processIdentifier,
                              appName: app.localizedName ?? "", title: title)
        let previous = list.mode(of: wid)
        let now = list.toggle(wid, mode: mode)
        if previous == .preview { previews[wid]?.onClose = nil; previews.removeValue(forKey: wid)?.stop() }
        switch now {
        case nil:
            unpin(wid)
        case .raise:
            observe(pid: app.processIdentifier, window: element)
            raiseAll()
        case .preview:
            startPreview(wid)
        }
        publish()
        updateTimer()
    }

    func unpin(_ key: CGWindowID) {
        list.remove(key)
        borders.removeValue(forKey: key)?.orderOut(nil)
        if let preview = previews.removeValue(forKey: key) {
            preview.onClose = nil
            preview.stop()
        }
        if let pid = windows.removeValue(forKey: key)?.pid,
           !windows.values.contains(where: { $0.pid == pid }) {
            stopObserving(pid: pid)
        }
        publish()
        updateTimer()
    }

    private func startPreview(_ key: CGWindowID) {
        guard let pinned = windows[key] else { return }
        guard LivePreview.hasPermission else {
            list.remove(key)
            lastMessage = L("Podgląd na żywo wymaga uprawnienia „Nagrywanie ekranu”. Włącz Tessellarium w Ustawieniach systemowych → Prywatność i ochrona → Nagrywanie ekranu i audio.",
                            "Live preview needs the Screen Recording permission. Turn on Tessellarium in System Settings → Privacy & Security → Screen & System Audio Recording.")
            LivePreview.requestPermission()
            publish()
            return
        }
        borders.removeValue(forKey: key)?.orderOut(nil)
        let preview = LivePreview(windowID: key, ownerPID: pinned.pid)
        preview.onClose = { [weak self] in
            self?.previews[key] = nil
            self?.unpin(key)
        }
        previews[key] = preview
        let title = pinned.title.isEmpty ? pinned.appName : pinned.title
        Task { @MainActor in
            let ok = await preview.start(opacity: self.settings.previewOpacity, title: title)
            if !ok {
                self.lastMessage = L("Nie udało się pokazać podglądu tego okna.", "Couldn't show a preview of this window.")
                self.unpin(key)
            }
        }
    }

    private func publish() {
        pins = list.entries.compactMap { entry in windows[entry.key].map { PinItem(pin: $0, mode: entry.mode) } }
    }

    // MARK: Raising

    private func updateTimer() {
        let needed = !list.raiseOrder.isEmpty
        if needed && timer == nil {
            // A safety net for changes no notification reports (e.g. clicking another window of the same app).
            let t = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated { self?.raiseAll() }
            }
            t.tolerance = 0.3
            RunLoop.main.add(t, forMode: .common)
            timer = t
        } else if !needed {
            timer?.invalidate()
            timer = nil
        }
    }

    /// Notifications often arrive before the new window is in front, so raise a moment later.
    func scheduleRaise() {
        guard !list.raiseOrder.isEmpty else { return }
        pendingRaise?.cancel()
        let item = DispatchWorkItem { [weak self] in
            MainActor.assumeIsolated { self?.raiseAll() }
        }
        pendingRaise = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.06, execute: item)
    }

    private func raiseAll() {
        // Forget windows that were closed.
        let dead = list.prune { key in
            guard let pinned = windows[key] else { return false }
            return AX.copy(pinned.element, kAXRoleAttribute) != nil
        }
        for key in dead { unpin(key) }

        // Don't fight the user while they drag or resize with the mouse.
        if NSEvent.pressedMouseButtons != 0 { return }

        for key in list.raiseOrder {
            guard let pinned = windows[key] else { continue }
            let minimized = (AX.copy(pinned.element, kAXMinimizedAttribute) as? Bool) ?? false
            if minimized {
                borders[key]?.orderOut(nil)
                continue
            }
            AXUIElementPerformAction(pinned.element, kAXRaiseAction as CFString)
            updateBorder(key)
        }
    }

    // MARK: Border

    private func refreshBorders() {
        for key in list.raiseOrder { updateBorder(key) }
        if !settings.showBorder {
            for border in borders.values { border.orderOut(nil) }
            borders.removeAll()
        }
    }

    private func updateBorder(_ key: CGWindowID) {
        guard settings.showBorder, list.mode(of: key) == .raise,
              let pinned = windows[key], let axFrame = AX.frame(of: pinned.element) else { return }
        let border = borders[key] ?? PinBorderWindow()
        borders[key] = border
        let width = CGFloat(settings.borderWidth)
        border.update(frame: PinGeometry.borderFrame(around: ScreenGeometry.flip(axFrame), width: width),
                      color: settings.borderColor.nsColor, width: width)
        // Directly above the pinned window, so windows that cover it cover the border too.
        border.order(.above, relativeTo: Int(key))
    }

    // MARK: Accessibility notifications

    private func observe(pid: pid_t, window: AXUIElement) {
        if observers[pid] == nil {
            var observer: AXObserver?
            guard AXObserverCreate(pid, onTopAXCallback, &observer) == .success, let observer else { return }
            CFRunLoopAddSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(observer), .defaultMode)
            observers[pid] = observer
            let app = AXUIElementCreateApplication(pid)
            let refcon = Unmanaged.passUnretained(self).toOpaque()
            AXObserverAddNotification(observer, app, kAXFocusedWindowChangedNotification as CFString, refcon)
        }
        guard let observer = observers[pid] else { return }
        let refcon = Unmanaged.passUnretained(self).toOpaque()
        for note in [kAXMovedNotification, kAXResizedNotification, kAXUIElementDestroyedNotification, kAXWindowMiniaturizedNotification] {
            AXObserverAddNotification(observer, window, note as CFString, refcon)
        }
    }

    private func stopObserving(pid: pid_t) {
        guard let observer = observers.removeValue(forKey: pid) else { return }
        CFRunLoopRemoveSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(observer), .defaultMode)
    }

    fileprivate func handleAX(_ notification: String) {
        switch notification {
        case kAXMovedNotification, kAXResizedNotification:
            for key in list.raiseOrder { updateBorder(key) }
        default:
            scheduleRaise()
        }
    }
}

private func onTopAXCallback(_ observer: AXObserver, _ element: AXUIElement, _ notification: CFString, _ refcon: UnsafeMutableRawPointer?) {
    guard let refcon else { return }
    let module = Unmanaged<OnTopModule>.fromOpaque(refcon).takeUnretainedValue()
    let name = notification as String
    MainActor.assumeIsolated { module.handleAX(name) }
}

/// A click-through coloured frame around a pinned window.
final class PinBorderWindow: NSPanel {
    private let shape = CAShapeLayer()

    init() {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = true
        level = .normal
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        let view = NSView()
        view.layer = CALayer()
        view.wantsLayer = true
        shape.fillColor = nil
        view.layer?.addSublayer(shape)
        contentView = view
    }

    override var canBecomeKey: Bool { false }

    func update(frame: CGRect, color: NSColor, width: CGFloat) {
        setFrame(frame, display: false)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        shape.frame = CGRect(origin: .zero, size: frame.size)
        let inset = width / 2
        shape.path = CGPath(roundedRect: shape.bounds.insetBy(dx: inset, dy: inset),
                            cornerWidth: 12 + inset, cornerHeight: 12 + inset, transform: nil)
        shape.strokeColor = color.cgColor
        shape.lineWidth = width
        CATransaction.commit()
    }
}

// MARK: - Menu bar

struct OnTopMenuSection: View {
    @ObservedObject var module: OnTopModule

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if module.pins.isEmpty {
                Text(KeyLabels.format(L("Kliknij okno i naciśnij ⌃⌥T, żeby je przypiąć. ⌃⌥⇧T otwiera podgląd na żywo.",
                                        "Click a window and press ⌃⌥T to pin it. ⌃⌥⇧T opens a live preview.")))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(module.pins) { item in
                HStack(spacing: 8) {
                    Image(systemName: item.mode == .raise ? "pin.fill" : "pip")
                        .foregroundStyle(.secondary)
                    Text(item.pin.title.isEmpty ? item.pin.appName : "\(item.pin.appName): \(item.pin.title)")
                        .lineLimit(1)
                    Spacer()
                    Button {
                        module.unpin(item.pin.id)
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                    }
                    .buttonStyle(.borderless)
                    .help(L("Odepnij", "Unpin"))
                }
                .font(.system(size: 12, weight: .medium, design: .rounded))
            }
            if let message = module.lastMessage {
                Text(message)
                    .font(.caption)
                    .foregroundStyle(Color.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// MARK: - Settings page

struct OnTopSettingsView: View {
    @ObservedObject var store: SettingsStore
    @ObservedObject var module: OnTopModule

    private var s: Binding<OnTopSettings> { $store.settings.onTop }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 14) {
                IconBadge(symbol: module.symbol, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Always On Top").font(.system(size: 28, weight: .bold, design: .rounded))
                    Text(L("Przypnij dowolne okno nad innymi.", "Pin any window above the others."))
                        .foregroundStyle(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                SectionTitle(text: L("Jak to działa", "How it works"))
                modeRow(symbol: "pin.fill", keys: "⌃⌥T",
                        title: L("Na wierzchu", "On top"),
                        text: L("Kliknij okno i naciśnij skrót. Okno działa normalnie, a Tessellarium wyciąga je z powrotem na wierzch, gdy coś je zasłoni. Na ułamek sekundy może mignąć pod innym oknem. Ten sam skrót odpina.",
                                "Click a window and press the shortcut. The window works as usual, and Tessellarium brings it back on top when something covers it. It may flicker under another window for a split second. The same shortcut unpins."))
                modeRow(symbol: "pip", keys: "⌃⌥⇧T",
                        title: L("Podgląd na żywo", "Live preview"),
                        text: L("Pływająca kopia okna, zawsze nad wszystkim, także nad oknami na pełnym ekranie. Służy do oglądania (np. film, postęp, kamera). Dwuklik przenosi do oryginału. Wymaga uprawnienia „Nagrywanie ekranu”.",
                                "A floating copy of the window, always above everything, full-screen apps included. It's for watching (a video, progress, a camera). Double-click jumps to the original. Needs the Screen Recording permission."))
                Text(L("macOS nie pozwala aplikacjom na stałe przypiąć cudzego okna, dlatego są dwa sposoby.",
                       "macOS doesn't let apps permanently pin another app's window, so there are two ways."))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .glassCard()

            VStack(alignment: .leading, spacing: 6) {
                SectionTitle(text: L("Wygląd", "Appearance"))
                SettingRow(title: L("Ramka wokół przypiętego okna", "Border around pinned windows")) {
                    Toggle("", isOn: s.showBorder).toggleStyle(.switch).labelsHidden()
                }
                SettingRow(title: L("Kolor ramki", "Border colour")) {
                    ColorPicker("", selection: Binding(
                        get: { Color(nsColor: s.wrappedValue.borderColor.nsColor) },
                        set: { s.wrappedValue.borderColor = RGBAColor(NSColor($0)) }
                    ))
                    .labelsHidden()
                }
                SettingRow(title: L("Grubość ramki", "Border width")) {
                    Slider(value: s.borderWidth, in: 2...10).frame(width: 220)
                }
                SettingRow(title: L("Krycie podglądu", "Preview opacity")) {
                    Slider(value: s.previewOpacity, in: 0.3...1).frame(width: 220)
                }
                SettingRow(title: L("Skróty klawiszowe", "Keyboard shortcuts"),
                           subtitle: KeyLabels.format(L("⌃⌥T przypnij · ⌃⌥⇧T podgląd na żywo", "⌃⌥T pin · ⌃⌥⇧T live preview"))) {
                    Toggle("", isOn: s.hotkeysEnabled).toggleStyle(.switch).labelsHidden()
                }
            }
            .glassCard()

            if !module.pins.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    SectionTitle(text: L("Przypięte teraz", "Pinned now"))
                    OnTopMenuSection(module: module)
                }
                .glassCard()
            }
        }
    }

    private func modeRow(symbol: String, keys: String, title: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            IconBadge(symbol: symbol, size: 30)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(title).font(.system(size: 14, weight: .semibold, design: .rounded))
                    KeyCap(keys: keys)
                }
                Text(text)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
