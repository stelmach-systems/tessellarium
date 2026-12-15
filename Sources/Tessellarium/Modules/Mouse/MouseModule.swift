import AppKit
import Carbon
import Combine
import SwiftUI

/// Mouse Utilities: find the pointer (spotlight), highlight clicks and draw crosshairs.
/// Event monitors are installed only for the features that are on, so an idle module costs nothing.
@MainActor
final class MouseModule: TessellariumModule, ObservableObject {
    let id = "mouse"
    let name = "Mouse Utilities"
    let symbol = "cursorarrow.rays"
    var summary: String { L("Znajdź kursor, podświetlaj kliknięcia, celownik", "Find the pointer, highlight clicks, crosshairs") }
    let enabledByDefault = true

    private let store: SettingsStore
    private let overlay = MouseOverlay()
    private var monitors: [Any] = []
    private var subscription: AnyCancellable?
    private var spotlightTimeout: DispatchWorkItem?
    private var doubleTap = DoubleTapDetector()
    private var shake = ShakeDetector()
    private var lastMouse: CGPoint?
    private(set) var isRunning = false

    init(store: SettingsStore) {
        self.store = store
    }

    var settings: MouseSettings { store.settings.mouse }

    // MARK: Lifecycle

    func start() {
        guard !isRunning else { return }
        isRunning = true
        subscription = store.$settings
            .map(\.mouse)
            .removeDuplicates()
            .sink { [weak self] _ in
                // Published before the value is stored, so apply on the next turn.
                Task { @MainActor in self?.apply() }
            }
        registerHotkeys()
        apply()
    }

    func stop() {
        isRunning = false
        subscription = nil
        HotKeyCenter.shared.unregister(owner: id)
        removeMonitors()
        overlay.hideAll()
    }

    func makeSettingsView() -> AnyView {
        AnyView(MouseSettingsView(store: store, module: self))
    }

    func makeMenuSection() -> AnyView? {
        AnyView(MouseMenuSection(store: store, module: self))
    }

    // MARK: State

    private var hotkeysRegisteredFor: Bool?

    /// Brings overlays and monitors in line with the settings.
    private func apply() {
        guard isRunning else { return }
        if hotkeysRegisteredFor != settings.hotkeysEnabled { registerHotkeys() }
        if settings.crosshairsOn {
            overlay.showCrosshairs(at: NSEvent.mouseLocation,
                                   color: settings.crosshairColor.nsColor.withAlphaComponent(settings.crosshairOpacity),
                                   thickness: settings.crosshairThickness, gap: settings.crosshairGap)
        } else {
            overlay.hideCrosshairs()
        }
        installMonitors()
    }

    private func registerHotkeys() {
        let center = HotKeyCenter.shared
        center.unregister(owner: id)
        hotkeysRegisteredFor = settings.hotkeysEnabled
        guard isRunning, settings.hotkeysEnabled else { return }
        let base = controlKey | optionKey | shiftKey
        center.register(owner: id, keyCode: kVK_ANSI_F, modifiers: base) { [weak self] in self?.findMouse() }
        center.register(owner: id, keyCode: kVK_ANSI_H, modifiers: base) { [weak self] in self?.toggleHighlighter() }
        center.register(owner: id, keyCode: kVK_ANSI_P, modifiers: base) { [weak self] in self?.toggleCrosshairs() }
    }

    func toggleHighlighter() {
        store.settings.mouse.highlighterOn.toggle()
    }

    func toggleCrosshairs() {
        store.settings.mouse.crosshairsOn.toggle()
    }

    // MARK: Find my mouse

    func findMouse() {
        guard isRunning else { return }
        overlay.showSpotlight(at: NSEvent.mouseLocation, radius: settings.spotlightRadius, dim: settings.dimOpacity)
        installMonitors()
        scheduleSpotlightTimeout()
    }

    private func scheduleSpotlightTimeout() {
        spotlightTimeout?.cancel()
        let item = DispatchWorkItem { [weak self] in
            MainActor.assumeIsolated { self?.dismissSpotlight() }
        }
        spotlightTimeout = item
        // Goes away by itself after a few seconds of stillness.
        DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: item)
    }

    private func dismissSpotlight() {
        spotlightTimeout?.cancel()
        spotlightTimeout = nil
        guard overlay.spotlightVisible else { return }
        overlay.hideSpotlight()
        installMonitors()
    }

    // MARK: Event monitors

    private func removeMonitors() {
        for monitor in monitors { NSEvent.removeMonitor(monitor) }
        monitors.removeAll()
    }

    private func installMonitors() {
        removeMonitors()
        guard isRunning else { return }
        let s = settings
        let spotlight = overlay.spotlightVisible

        var mouseMoves: NSEvent.EventTypeMask = []
        if s.crosshairsOn || spotlight || (s.findEnabled && s.findActivation == .shake) {
            mouseMoves = [.mouseMoved, .leftMouseDragged, .rightMouseDragged, .otherMouseDragged]
        }
        var clicks: NSEvent.EventTypeMask = []
        if s.highlighterOn || spotlight {
            clicks = [.leftMouseDown, .rightMouseDown, .otherMouseDown]
        }
        var keys: NSEvent.EventTypeMask = []
        if (s.findEnabled && s.findActivation == .doubleControl) || spotlight {
            keys = [.flagsChanged, .keyDown]
        }
        let mask = mouseMoves.union(clicks).union(keys)
        guard !mask.isEmpty else { return }

        if let global = NSEvent.addGlobalMonitorForEvents(matching: mask, handler: { [weak self] event in
            MainActor.assumeIsolated { self?.handle(event) }
        }) {
            monitors.append(global)
        }
        // Global monitors don't see events aimed at this app's own windows.
        if let local = NSEvent.addLocalMonitorForEvents(matching: mask, handler: { [weak self] event in
            MainActor.assumeIsolated { self?.handle(event) }
            return event
        }) {
            monitors.append(local)
        }
    }

    private func handle(_ event: NSEvent) {
        let point = NSEvent.mouseLocation
        switch event.type {
        case .mouseMoved, .leftMouseDragged, .rightMouseDragged, .otherMouseDragged:
            if settings.crosshairsOn { overlay.moveCrosshairs(to: point) }
            if overlay.spotlightVisible {
                overlay.moveSpotlight(to: point)
                scheduleSpotlightTimeout()
            } else if settings.findEnabled && settings.findActivation == .shake {
                let dx = lastMouse.map { point.x - $0.x } ?? 0
                if shake.moved(dx: dx, time: event.timestamp) { findMouse() }
            }
            lastMouse = point

        case .leftMouseDown, .rightMouseDown, .otherMouseDown:
            if overlay.spotlightVisible { dismissSpotlight() }
            if settings.highlighterOn {
                let color = event.type == .rightMouseDown ? settings.rightClickColor : settings.leftClickColor
                overlay.ripple(at: point, color: color.nsColor, radius: settings.highlightRadius)
            }

        case .keyDown:
            doubleTap.otherInput()
            if overlay.spotlightVisible { dismissSpotlight() }

        case .flagsChanged:
            let mods = event.modifierFlags.intersection([.control, .option, .shift, .command, .function, .capsLock])
            if doubleTap.modifierChanged(watchedAlone: mods == .control, allReleased: mods.isEmpty, time: event.timestamp),
               settings.findEnabled, settings.findActivation == .doubleControl {
                if overlay.spotlightVisible { dismissSpotlight() } else { findMouse() }
            }

        default:
            break
        }
    }
}

// MARK: - Menu bar

struct MouseMenuSection: View {
    @ObservedObject var store: SettingsStore
    let module: MouseModule

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Button {
                    AppActions.closePopover()
                    // After the popover is gone, so the spotlight isn't drawn over it.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                        MainActor.assumeIsolated { module.findMouse() }
                    }
                } label: {
                    Label(L("Znajdź kursor", "Find pointer"), systemImage: "scope")
                }
                .buttonStyle(GlassButtonStyle())
                Spacer()
            }
            toggleRow(L("Podświetlaj kliknięcia", "Highlight clicks"), "⌃⌥⇧H", $store.settings.mouse.highlighterOn)
            toggleRow(L("Celownik", "Crosshairs"), "⌃⌥⇧P", $store.settings.mouse.crosshairsOn)
        }
    }

    private func toggleRow(_ title: String, _ keys: String, _ isOn: Binding<Bool>) -> some View {
        HStack(spacing: 8) {
            Text(title)
            Spacer()
            Text(KeyLabels.format(keys)).font(.caption2).foregroundStyle(.secondary)
            Toggle("", isOn: isOn)
                .toggleStyle(.switch)
                .labelsHidden()
                .controlSize(.mini)
        }
        .font(.system(size: 12, weight: .medium, design: .rounded))
    }
}

// MARK: - Settings page

struct MouseSettingsView: View {
    @ObservedObject var store: SettingsStore
    let module: MouseModule

    private var s: Binding<MouseSettings> { $store.settings.mouse }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 14) {
                IconBadge(symbol: module.symbol, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Mouse Utilities").font(.system(size: 28, weight: .bold, design: .rounded))
                    Text(L("Pomaga szybko znaleźć kursor na dużych monitorach i pokazać, gdzie klikasz.",
                           "Helps you find the pointer on big monitors and show where you click."))
                        .foregroundStyle(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                SectionTitle(text: L("Znajdź kursor", "Find my mouse"))
                SettingRow(title: L("Włączone", "On"),
                           subtitle: L("Przyciemnia ekran z jasnym kręgiem wokół kursora. Znika po kliknięciu, klawiszu albo 3 s bez ruchu.",
                                       "Dims the screen with a bright circle around the pointer. Goes away on a click, a key or after 3 s without movement.")) {
                    Toggle("", isOn: s.findEnabled).toggleStyle(.switch).labelsHidden()
                }
                SettingRow(title: L("Jak włączać", "Activate with")) {
                    Picker("", selection: s.findActivation) {
                        ForEach(FindMouseActivation.allCases) { Text($0.title).tag($0) }
                    }
                    .labelsHidden()
                    .frame(width: 220)
                }
                SettingRow(title: L("Promień kręgu", "Circle radius")) {
                    Slider(value: s.spotlightRadius, in: 50...300).frame(width: 220)
                }
                SettingRow(title: L("Przyciemnienie", "Dimming")) {
                    Slider(value: s.dimOpacity, in: 0.2...0.9).frame(width: 220)
                }
                Button(L("Wypróbuj", "Try it")) { module.findMouse() }
                    .buttonStyle(GlassButtonStyle(prominent: true))
                    .padding(.top, 4)
            }
            .glassCard()

            VStack(alignment: .leading, spacing: 6) {
                SectionTitle(text: L("Podświetlanie kliknięć", "Click highlighter"))
                SettingRow(title: L("Włączone", "On"),
                           subtitle: L("Kolorowy krąg przy każdym kliknięciu. Przydaje się przy nagrywaniu ekranu i prezentacjach.",
                                       "A coloured ring at every click. Handy for screen recordings and presentations.")) {
                    Toggle("", isOn: s.highlighterOn).toggleStyle(.switch).labelsHidden()
                }
                SettingRow(title: L("Lewy przycisk", "Left button")) { colorPicker(s.leftClickColor) }
                SettingRow(title: L("Prawy przycisk", "Right button")) { colorPicker(s.rightClickColor) }
                SettingRow(title: L("Rozmiar", "Size")) {
                    Slider(value: s.highlightRadius, in: 12...60).frame(width: 220)
                }
            }
            .glassCard()

            VStack(alignment: .leading, spacing: 6) {
                SectionTitle(text: L("Celownik", "Crosshairs"))
                SettingRow(title: L("Włączony", "On"),
                           subtitle: L("Linie przez cały ekran, przecinające się na kursorze.",
                                       "Lines across the whole screen that meet at the pointer.")) {
                    Toggle("", isOn: s.crosshairsOn).toggleStyle(.switch).labelsHidden()
                }
                SettingRow(title: L("Kolor", "Colour")) { colorPicker(s.crosshairColor) }
                SettingRow(title: L("Grubość", "Thickness")) {
                    Slider(value: s.crosshairThickness, in: 1...12).frame(width: 220)
                }
                SettingRow(title: L("Krycie", "Opacity")) {
                    Slider(value: s.crosshairOpacity, in: 0.2...1).frame(width: 220)
                }
                SettingRow(title: L("Odstęp wokół kursora", "Gap around the pointer")) {
                    Slider(value: s.crosshairGap, in: 0...80).frame(width: 220)
                }
            }
            .glassCard()

            VStack(alignment: .leading, spacing: 6) {
                SectionTitle(text: L("Skróty", "Shortcuts"))
                SettingRow(title: L("Skróty klawiszowe", "Keyboard shortcuts"),
                           subtitle: KeyLabels.format(L("⌃⌥⇧F znajdź kursor · ⌃⌥⇧H podświetlanie · ⌃⌥⇧P celownik",
                                       "⌃⌥⇧F find pointer · ⌃⌥⇧H highlighter · ⌃⌥⇧P crosshairs"))) {
                    Toggle("", isOn: s.hotkeysEnabled).toggleStyle(.switch).labelsHidden()
                }
            }
            .glassCard()
        }
    }

    private func colorPicker(_ color: Binding<RGBAColor>) -> some View {
        ColorPicker("", selection: Binding(
            get: { Color(nsColor: color.wrappedValue.nsColor) },
            set: { color.wrappedValue = RGBAColor(NSColor($0)) }
        ))
        .labelsHidden()
    }
}
