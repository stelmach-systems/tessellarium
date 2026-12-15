import AppKit
import Carbon
import Combine
import SwiftUI

/// Window zones: split a screen into custom areas and snap windows into them.
@MainActor
final class ZonesModule: TessellariumModule {
    let id = "zones"
    let name = "Zones"
    let symbol = "rectangle.split.3x1.fill"
    var summary: String { KeyLabels.format(L("Strefy okien: przeciągnij okno z ⇧ albo użyj skrótów ⌃⌥", "Window zones: drag a window with ⇧ or use ⌃⌥ shortcuts")) }
    let enabledByDefault = true

    private let store: SettingsStore
    private let dragMonitor = DragMonitor()
    private var tapRetry: Task<Void, Never>?
    /// True while window drags are being watched (shown in the menu when it is not).
    private(set) var isTrackingDrags = false
    private let overlay = ZoneOverlayController()
    private var spanAnchor: CGPoint?
    private var pendingTarget: CGRect?
    private var permissionSubscription: AnyCancellable?
    /// Per-drag cache: screen, layout and zone rects stay the same during one drag.
    private var dragCache: (screen: NSScreen, axFrame: CGRect, layout: ZoneLayout, rects: [CGRect])?
    private(set) var isRunning = false

    init(store: SettingsStore) {
        self.store = store
    }

    private var settings: ZonesSettings { store.settings.zones }

    // MARK: Lifecycle

    func start() {
        guard !isRunning else { return }
        isRunning = true
        dragMonitor.onEvent = { [weak self] event in
            self?.handleDrag(event)
        }
        permissionSubscription = Permissions.shared.$isTrusted
            .removeDuplicates()
            .sink { [weak self] trusted in
                guard let self, self.isRunning else { return }
                if trusted {
                    self.startDragMonitorWithRetry()
                } else {
                    self.tapRetry?.cancel()
                    self.dragMonitor.stop()
                    self.isTrackingDrags = false
                }
            }
        registerHotkeys()
    }

    /// Right after the Accessibility switch is turned on, macOS can still refuse the event tap
    /// for a moment. Keep trying for a minute instead of giving up after the first attempt.
    private func startDragMonitorWithRetry() {
        tapRetry?.cancel()
        if dragMonitor.start() {
            isTrackingDrags = true
            return
        }
        isTrackingDrags = false
        tapRetry = Task { @MainActor [weak self] in
            for attempt in 1...30 {
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                guard let self, !Task.isCancelled, self.isRunning, Permissions.shared.isTrusted else { return }
                if self.dragMonitor.start() {
                    dragLog.info("Event tap started after \(attempt, privacy: .public) retries")
                    self.isTrackingDrags = true
                    return
                }
            }
        }
    }

    func stop() {
        isRunning = false
        tapRetry?.cancel()
        isTrackingDrags = false
        permissionSubscription = nil
        dragMonitor.stop()
        overlay.hide()
        HotKeyCenter.shared.unregister(owner: id)
    }

    func makeSettingsView() -> AnyView {
        AnyView(ZonesSettingsView(store: store, module: self))
    }

    func makeMenuSection() -> AnyView? {
        AnyView(ZonesMenuSection(store: store, module: self))
    }

    // MARK: Layouts

    func layout(for screen: NSScreen) -> ZoneLayout {
        settings.layout(forScreenID: screen.stableID, ultrawide: screen.isUltrawide)
    }

    func assign(_ layout: ZoneLayout, to screen: NSScreen) {
        store.settings.zones.screenLayouts[screen.stableID] = layout.id
    }

    private func zoneRects(on screen: NSScreen) -> [CGRect] {
        ZoneGeometry.rects(for: layout(for: screen), in: ScreenGeometry.axVisibleFrame(of: screen))
    }

    // MARK: Dragging

    private func handleDrag(_ event: DragMonitor.Event) {
        switch event {
        case let .moved(_, point, flags):
            updateDrag(point: point, flags: flags)
        case let .ended(window, point, flags):
            updateDrag(point: point, flags: flags)
            let target = pendingTarget
            finishDrag()
            if let target {
                // Let the app finish its own drag handling first, then snap.
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 40_000_000)
                    AX.setFrame(window, to: target)
                }
            }
        }
    }

    private func updateDrag(point: CGPoint, flags: CGEventFlags) {
        let s = settings
        let held = flags.contains(s.dragModifier.cgFlag)
        let active = s.activateWithoutModifier ? !held : held
        guard active, let geometry = dragGeometry(at: point) else {
            finishDrag()
            return
        }

        let spanning = s.spanModifier != s.dragModifier && flags.contains(s.spanModifier.cgFlag)
        if spanning {
            if spanAnchor == nil || !geometry.axFrame.contains(spanAnchor!) {
                spanAnchor = point
            }
        } else {
            spanAnchor = nil
        }

        let selected = ZoneGeometry.selection(
            in: geometry.rects,
            point: point,
            anchor: spanAnchor,
            gapTolerance: CGFloat(geometry.layout.spacing) + 8
        )
        pendingTarget = ZoneGeometry.union(selected.map { geometry.rects[$0] })
        overlay.show(on: geometry.screen, layout: geometry.layout, highlighted: Set(selected), showNumbers: s.showZoneNumbers)
    }

    /// Screen + zones under the cursor, reused for the whole drag while the cursor stays on one screen.
    private func dragGeometry(at point: CGPoint) -> (screen: NSScreen, axFrame: CGRect, layout: ZoneLayout, rects: [CGRect])? {
        if let cache = dragCache, cache.axFrame.contains(point) {
            return cache
        }
        guard let screen = ScreenGeometry.screen(containingAX: point) else { return nil }
        let layout = layout(for: screen)
        let rects = ZoneGeometry.rects(for: layout, in: ScreenGeometry.axVisibleFrame(of: screen))
        let entry = (screen: screen, axFrame: ScreenGeometry.axFrame(of: screen), layout: layout, rects: rects)
        dragCache = entry
        return entry
    }

    private func finishDrag() {
        dragCache = nil
        overlay.hide()
        pendingTarget = nil
        spanAnchor = nil
    }

    // MARK: Keyboard

    func registerHotkeys() {
        let center = HotKeyCenter.shared
        center.unregister(owner: id)
        guard isRunning, settings.hotkeysEnabled else { return }

        let base = controlKey | optionKey
        center.register(owner: id, keyCode: kVK_LeftArrow, modifiers: base) { [weak self] in self?.moveFocused(by: -1) }
        center.register(owner: id, keyCode: kVK_RightArrow, modifiers: base) { [weak self] in self?.moveFocused(by: 1) }
        center.register(owner: id, keyCode: kVK_LeftArrow, modifiers: base | shiftKey) { [weak self] in self?.extendFocused(by: -1) }
        center.register(owner: id, keyCode: kVK_RightArrow, modifiers: base | shiftKey) { [weak self] in self?.extendFocused(by: 1) }
        center.register(owner: id, keyCode: kVK_Return, modifiers: base) { [weak self] in self?.fillScreen() }
        center.register(owner: id, keyCode: kVK_ANSI_E, modifiers: base) { AppActions.openEditor() }

        let digits = [kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3, kVK_ANSI_4, kVK_ANSI_5,
                      kVK_ANSI_6, kVK_ANSI_7, kVK_ANSI_8, kVK_ANSI_9]
        for (index, key) in digits.enumerated() {
            center.register(owner: id, keyCode: key, modifiers: base) { [weak self] in self?.snapFocused(toZone: index) }
        }
    }

    private struct FocusContext {
        let window: AXUIElement
        let frame: CGRect
        let screen: NSScreen
    }

    private func focusedContext() -> FocusContext? {
        guard let app = NSWorkspace.shared.frontmostApplication,
              let window = AX.focusedWindow(pid: app.processIdentifier),
              let frame = AX.frame(of: window),
              let screen = ScreenGeometry.screen(forAXRect: frame) else {
            NSSound.beep()
            return nil
        }
        return FocusContext(window: window, frame: frame, screen: screen)
    }

    /// ⌃⌥1…9: put the focused window into zone N (numbers as shown in the overlay and editor).
    func snapFocused(toZone index: Int) {
        guard let ctx = focusedContext() else { return }
        let rects = zoneRects(on: ctx.screen)
        guard index < rects.count else {
            NSSound.beep()
            return
        }
        AX.setFrame(ctx.window, to: rects[index])
    }

    /// ⌃⌥← / →: move to the neighbouring zone; past the last zone, continue on the next monitor.
    func moveFocused(by direction: Int) {
        guard let ctx = focusedContext() else { return }
        let rects = zoneRects(on: ctx.screen)
        let order = ZoneGeometry.spatialOrder(rects)
        guard !order.isEmpty else { return }

        let position: Int
        if let current = order.firstIndex(where: { ZoneGeometry.iou(rects[$0], ctx.frame) > 0.75 }) {
            position = current + direction
        } else {
            let covered = ZoneGeometry.coveredPositions(order: order, rects: rects, frame: ctx.frame)
            if let lo = covered.min(), let hi = covered.max() {
                position = direction > 0 ? hi + 1 : lo - 1
            } else {
                position = direction > 0 ? 0 : order.count - 1
            }
        }

        if order.indices.contains(position) {
            AX.setFrame(ctx.window, to: rects[order[position]])
            return
        }

        let screens = ScreenGeometry.screensLeftToRight()
        if screens.count > 1, let index = screens.firstIndex(of: ctx.screen) {
            let next = screens[(index + direction + screens.count) % screens.count]
            let nextRects = zoneRects(on: next)
            let nextOrder = ZoneGeometry.spatialOrder(nextRects)
            guard let target = direction > 0 ? nextOrder.first : nextOrder.last else { return }
            AX.setFrame(ctx.window, to: nextRects[target])
        } else {
            let wrapped = direction > 0 ? order[0] : order[order.count - 1]
            AX.setFrame(ctx.window, to: rects[wrapped])
        }
    }

    /// ⌃⌥⇧← / →: grow the window over the neighbouring zone (multi-zone spanning).
    func extendFocused(by direction: Int) {
        guard let ctx = focusedContext() else { return }
        let rects = zoneRects(on: ctx.screen)
        let order = ZoneGeometry.spatialOrder(rects)
        let covered = ZoneGeometry.coveredPositions(order: order, rects: rects, frame: ctx.frame)
        guard let lo = covered.min(), let hi = covered.max() else {
            moveFocused(by: direction)
            return
        }
        let added = direction > 0 ? hi + 1 : lo - 1
        guard order.indices.contains(added) else {
            NSSound.beep()
            return
        }
        let positions = covered + [added]
        if let target = ZoneGeometry.union(positions.map { rects[order[$0]] }) {
            AX.setFrame(ctx.window, to: target)
        }
    }

    /// ⌃⌥↩: fill the whole usable screen area (keeping the layout's spacing).
    func fillScreen() {
        guard let ctx = focusedContext() else { return }
        let spacing = CGFloat(layout(for: ctx.screen).spacing)
        let target = ScreenGeometry.axVisibleFrame(of: ctx.screen).insetBy(dx: spacing, dy: spacing)
        AX.setFrame(ctx.window, to: target)
    }

    // MARK: Benchmark (`Tessellarium --bench`)

    /// Feeds synthetic drag events through the real drag path (zone hit-testing + overlay
    /// rendering) and returns timings in milliseconds. Needs no Accessibility permission.
    func runDragBenchmark(iterations: Int) -> [String: Double] {
        guard let screen = NSScreen.main else { return [:] }
        let frame = ScreenGeometry.axVisibleFrame(of: screen)
        let s = settings
        let showFlags: CGEventFlags = s.activateWithoutModifier ? [] : s.dragModifier.cgFlag
        let spanFlags = showFlags.union(s.spanModifier.cgFlag)
        var durations: [Double] = []
        durations.reserveCapacity(iterations)
        var renders = 0
        var updateOnly: [Double] = [], flushRender: [Double] = [], flushIdle: [Double] = []

        for i in 0..<iterations {
            let t = Double(i) / Double(max(iterations, 1))
            let point = CGPoint(
                x: frame.minX + frame.width * (0.5 + 0.49 * sin(t * 40)),
                y: frame.midY + frame.height * 0.45 * cos(t * 13)
            )
            let flags = (i / 400) % 3 == 2 ? spanFlags : showFlags
            let before = overlay.renderCount
            let start = DispatchTime.now().uptimeNanoseconds
            updateDrag(point: point, flags: flags)
            let mid = DispatchTime.now().uptimeNanoseconds
            overlay.flushForBenchmark()
            let end = DispatchTime.now().uptimeNanoseconds
            durations.append(Double(end - start) / 1_000_000)
            updateOnly.append(Double(mid - start) / 1_000_000)
            if overlay.renderCount != before {
                renders += 1
                flushRender.append(Double(end - mid) / 1_000_000)
            } else {
                flushIdle.append(Double(end - mid) / 1_000_000)
            }
        }
        finishDrag()

        let sorted = durations.sorted()
        func pct(_ p: Double) -> Double { sorted.isEmpty ? 0 : sorted[min(sorted.count - 1, Int(Double(sorted.count) * p))] }
        func pct(_ values: [Double], _ p: Double) -> Double {
            let s = values.sorted()
            return s.isEmpty ? 0 : s[min(s.count - 1, Int(Double(s.count) * p))]
        }
        return [
            "updateDragP50Ms": pct(updateOnly, 0.50),
            "updateDragP99Ms": pct(updateOnly, 0.99),
            "updateDragMaxMs": updateOnly.max() ?? 0,
            "flushOnRenderP50Ms": pct(flushRender, 0.50),
            "flushOnRenderP95Ms": pct(flushRender, 0.95),
            "flushOnRenderMaxMs": flushRender.max() ?? 0,
            "flushNoRenderP50Ms": pct(flushIdle, 0.50),
            "flushNoRenderP95Ms": pct(flushIdle, 0.95),
            "slowNoRenderEvents": Double(flushIdle.filter { $0 > 4 }.count),
            "iterations": Double(iterations),
            "overlayUpdates": Double(renders),
            "avgMs": durations.reduce(0, +) / Double(max(durations.count, 1)),
            "p50Ms": pct(0.50),
            "p95Ms": pct(0.95),
            "p99Ms": pct(0.99),
            "maxMs": sorted.last ?? 0,
        ]
    }
}
