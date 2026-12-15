import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSPopoverDelegate {
    private let store = SettingsStore.shared
    private lazy var registry = ModuleRegistry(store: store)
    private var statusItem: NSStatusItem?
    private let popover = NSPopover()

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Register modules here. Each new tool is one more line.
        let zones = ZonesModule(store: store)
        registry.register(zones)
        registry.register(KeyboardModule(store: store))
        registry.register(MouseModule(store: store))
        registry.register(OnTopModule(store: store))
        registry.register(RenameModule(store: store))
        registry.register(WorkspacesModule(store: store))

        AppActions.openEditor = { [weak self] in self?.openEditor() }
        AppActions.openSettings = { [weak self] in self?.openSettings() }
        AppActions.closePopover = { [weak self] in self?.popover.performClose(nil) }

        Permissions.shared.startMonitoring()
        registry.startEnabledModules()
        setupStatusItem()

        let args = CommandLine.arguments
        if args.contains("--soak") || args.contains("--bench") {
            ZoneOverlayController.invisibleForTesting = true
            MouseOverlay.invisibleForTesting = true
        }
        if let index = args.firstIndex(of: "--soak") {
            let minutes = index + 1 < args.count ? Double(args[index + 1]) ?? 10 : 10
            Soak.run(minutes: minutes, withWindows: args.contains("--soak-windows"), zones: zones, openEditor: { [weak self] in self?.openEditor() },
                     openSettings: { [weak self] in self?.openSettings() })
            return
        }

        if CommandLine.arguments.contains("--bench") {
            Benchmark.run(zones: zones, openEditor: { [weak self] in self?.openEditor() },
                          openSettings: { [weak self] in self?.openSettings() })
            return
        }

        let updates = UpdateChecker.shared
        updates.onAvailabilityChange = { [weak self] update in
            self?.statusItem?.button?.image = update == nil ? BrandImages.menuBarIcon : BrandImages.menuBarIconWithBadge
        }
        updates.start()

        if !Permissions.shared.isTrusted {
            openSettings()
            Permissions.shared.request()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        store.saveNow()
    }

    private func setupStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = item.button {
            button.image = BrandImages.menuBarIcon
            button.target = self
            button.action = #selector(togglePopover(_:))
        }
        statusItem = item
        popover.behavior = .transient
        popover.animates = true
        popover.delegate = self
    }

    /// The popover's SwiftUI content exists only while it is shown, so it never
    /// re-renders in the background when settings change.
    private func makePopoverContent() -> NSViewController {
        let host = NSHostingController(rootView: MenuBarView(registry: registry, store: store))
        host.sizingOptions = .preferredContentSize
        return host
    }

    func popoverDidClose(_ notification: Notification) {
        popover.contentViewController = nil
    }

    @objc private func togglePopover(_ sender: Any?) {
        guard let button = statusItem?.button else { return }
        if popover.isShown {
            popover.performClose(sender)
        } else {
            NSApp.activate(ignoringOtherApps: true)
            if popover.contentViewController == nil {
                popover.contentViewController = makePopoverContent()
            }
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    func openEditor() {
        popover.performClose(nil)
        WindowRouter.shared.open(id: "editor", title: L("Tessellarium – edytor układów", "Tessellarium – layout editor"), size: CGSize(width: 1180, height: 760)) {
            LayoutEditorView(store: self.store)
        }
    }

    func openSettings() {
        popover.performClose(nil)
        WindowRouter.shared.open(id: "settings", title: L("Tessellarium – ustawienia", "Tessellarium – settings"), size: CGSize(width: 900, height: 640)) {
            SettingsView(registry: self.registry, store: self.store)
        }
    }
}
