import SwiftUI

/// A feature module: one self-contained productivity tool. Zones is the first one.
/// To add a module: implement this protocol and register it in AppDelegate.
@MainActor
protocol TessellariumModule: AnyObject {
    var id: String { get }
    var name: String { get }
    var symbol: String { get }
    var summary: String { get }
    var enabledByDefault: Bool { get }

    func start()
    func stop()

    /// Full settings page shown in the Settings window.
    func makeSettingsView() -> AnyView
    /// Optional quick controls shown in the menu bar popover.
    func makeMenuSection() -> AnyView?
}

@MainActor
final class ModuleRegistry: ObservableObject {
    @Published private(set) var modules: [any TessellariumModule] = []
    private let store: SettingsStore

    init(store: SettingsStore) {
        self.store = store
    }

    func register(_ module: any TessellariumModule) {
        modules.append(module)
    }

    func module(id: String) -> (any TessellariumModule)? {
        modules.first { $0.id == id }
    }

    func isEnabled(_ module: any TessellariumModule) -> Bool {
        store.settings.enabledModules[module.id] ?? module.enabledByDefault
    }

    func setEnabled(_ module: any TessellariumModule, _ enabled: Bool) {
        objectWillChange.send()
        store.settings.enabledModules[module.id] = enabled
        if enabled {
            module.start()
        } else {
            module.stop()
        }
    }

    func startEnabledModules() {
        for module in modules where isEnabled(module) {
            module.start()
        }
    }
}
