import AppKit
import ApplicationServices

/// Captures the windows on screen into a workspace and launches workspaces:
/// opens the apps that are not running and moves each window into its zone.
@MainActor
final class WorkspaceRunner {
    private let store: SettingsStore
    private var launchTask: Task<Void, Never>?

    init(store: SettingsStore) {
        self.store = store
    }

    // MARK: Screens

    static func currentScreens() -> [WorkspaceScreen] {
        ScreenGeometry.screensLeftToRight().map {
            WorkspaceScreen(id: $0.stableID, visible: ScreenGeometry.axVisibleFrame(of: $0))
        }
    }

    private func layout(forScreenID id: String, workspace: Workspace?) -> ZoneLayout? {
        let zones = store.settings.zones
        if let workspace, workspace.applyLayouts, let saved = workspace.layouts[id],
           let layout = zones.layouts.first(where: { $0.id == saved }) {
            return layout
        }
        let ultrawide = NSScreen.screens.first(where: { $0.stableID == id })?.isUltrawide ?? false
        return zones.layout(forScreenID: id, ultrawide: ultrawide)
    }

    // MARK: Capture

    /// One entry per visible app (its frontmost standard window), plus each screen's current Zones layout.
    func capture(name: String) -> Workspace {
        let screens = Self.currentScreens()
        var apps: [WorkspaceApp] = []
        let ownPID = ProcessInfo.processInfo.processIdentifier

        for app in orderedRunningApps() where app.processIdentifier != ownPID {
            guard let bundleID = app.bundleIdentifier,
                  let window = Self.standardWindows(pid: app.processIdentifier).first,
                  let frame = AX.frame(of: window),
                  let screen = ScreenGeometry.screen(forAXRect: frame) else { continue }
            let id = screen.stableID
            let index = screens.firstIndex(where: { $0.id == id }) ?? 0
            let visible = ScreenGeometry.axVisibleFrame(of: screen)
            let placement = WorkspacePlanner.placement(for: frame, visible: visible,
                                                       layout: layout(forScreenID: id, workspace: nil))
            apps.append(WorkspaceApp(bundleID: bundleID, name: app.localizedName ?? bundleID,
                                     screenID: id, screenIndex: index, placement: placement))
        }

        var layouts: [String: UUID] = [:]
        for screen in screens {
            if let layout = layout(forScreenID: screen.id, workspace: nil) { layouts[screen.id] = layout.id }
        }
        return Workspace(name: name, apps: apps, layouts: layouts)
    }

    /// Regular, visible apps, front to back (by the window list order).
    private func orderedRunningApps() -> [NSRunningApplication] {
        let running = NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular && !$0.isHidden }
        let info = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
            as? [[String: Any]] ?? []
        var order: [pid_t] = []
        for entry in info {
            guard (entry[kCGWindowLayer as String] as? Int) == 0,
                  let pid = entry[kCGWindowOwnerPID as String] as? pid_t,
                  !order.contains(pid) else { continue }
            order.append(pid)
        }
        return running
            .filter { order.contains($0.processIdentifier) }
            .sorted { (order.firstIndex(of: $0.processIdentifier) ?? .max) < (order.firstIndex(of: $1.processIdentifier) ?? .max) }
    }

    static func standardWindows(pid: pid_t) -> [AXUIElement] {
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.5)
        guard let windows = AX.copy(app, kAXWindowsAttribute) as? [AXUIElement] else { return [] }
        return windows.filter { window in
            AX.role(window) == kAXWindowRole
                && (AX.copy(window, kAXSubroleAttribute) as? String) == kAXStandardWindowSubrole
        }
    }

    // MARK: Launch

    /// Opens the workspace. `report` gets a short summary when it is done.
    func launch(_ workspace: Workspace, report: @escaping (String) -> Void) {
        launchTask?.cancel()
        if workspace.applyLayouts {
            for (screenID, layoutID) in workspace.layouts
            where NSScreen.screens.contains(where: { $0.stableID == screenID })
                && store.settings.zones.layouts.contains(where: { $0.id == layoutID }) {
                store.settings.zones.screenLayouts[screenID] = layoutID
            }
        }

        launchTask = Task { @MainActor [weak self] in
            guard let self else { return }
            var missing: [String] = []
            var placed = 0
            var pids: [pid_t] = []

            for entry in workspace.apps {
                if Task.isCancelled { return }
                guard let app = await self.runningOrLaunch(entry) else {
                    missing.append(entry.name)
                    continue
                }
                pids.append(app.processIdentifier)
                if app.isHidden { app.unhide() }
                if await self.place(entry, pid: app.processIdentifier, workspace: workspace) { placed += 1 }
            }

            if workspace.hideOthers {
                let ownPID = ProcessInfo.processInfo.processIdentifier
                for app in NSWorkspace.shared.runningApplications
                where app.activationPolicy == .regular && !pids.contains(app.processIdentifier) && app.processIdentifier != ownPID {
                    app.hide()
                }
            }
            if let first = pids.first, let app = NSRunningApplication(processIdentifier: first) {
                app.activate()
            }

            var text = L("„\(workspace.name)”: ułożono \(placed) z \(workspace.apps.count) okien.",
                         "“\(workspace.name)”: placed \(placed) of \(workspace.apps.count) windows.")
            if !missing.isEmpty {
                text += " " + L("Nie znaleziono: ", "Not found: ") + missing.joined(separator: ", ")
            }
            report(text)
        }
    }

    private func runningOrLaunch(_ entry: WorkspaceApp) async -> NSRunningApplication? {
        if let running = NSRunningApplication.runningApplications(withBundleIdentifier: entry.bundleID).first {
            return running
        }
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: entry.bundleID) else { return nil }
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = false
        return try? await NSWorkspace.shared.openApplication(at: url, configuration: configuration)
    }

    /// Waits up to 10 s for the app's first window, then moves it.
    private func place(_ entry: WorkspaceApp, pid: pid_t, workspace: Workspace) async -> Bool {
        let screens = Self.currentScreens()
        guard let screen = WorkspacePlanner.screen(for: entry, in: screens) else { return false }
        guard let target = WorkspacePlanner.target(for: entry.placement, visible: screen.visible,
                                                   layout: layout(forScreenID: screen.id, workspace: workspace)) else {
            return entry.placement == .keep
        }
        for _ in 0..<40 {
            if Task.isCancelled { return false }
            if let window = Self.standardWindows(pid: pid).first {
                if (AX.copy(window, kAXMinimizedAttribute) as? Bool) == true {
                    AXUIElementSetAttributeValue(window, kAXMinimizedAttribute as CFString, kCFBooleanFalse)
                }
                AX.setFrame(window, to: target)
                return true
            }
            try? await Task.sleep(nanoseconds: 250_000_000)
        }
        return false
    }
}
