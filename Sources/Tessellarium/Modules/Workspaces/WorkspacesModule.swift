import AppKit
import Carbon
import SwiftUI
import UniformTypeIdentifiers

/// PowerToys-style Workspaces: save the apps you work with and where their windows sit in your zones,
/// then bring the whole set back with one click or shortcut.
@MainActor
final class WorkspacesModule: ObservableObject, TessellariumModule {
    let id = "workspaces"
    let name = "Workspaces"
    let symbol = "square.grid.3x1.below.line.grid.1x2"
    var summary: String { KeyLabels.format(L("Zestawy aplikacji ułożone w strefach: ⌃⌥⇧1…9", "App sets arranged in your zones: ⌃⌥⇧1…9")) }
    let enabledByDefault = true

    private let store: SettingsStore
    private lazy var runner = WorkspaceRunner(store: store)
    @Published var message: String?
    private(set) var isRunning = false

    init(store: SettingsStore) {
        self.store = store
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        registerHotkeys()
    }

    func stop() {
        isRunning = false
        HotKeyCenter.shared.unregister(owner: id)
    }

    func registerHotkeys() {
        let center = HotKeyCenter.shared
        center.unregister(owner: id)
        guard isRunning, store.settings.workspaces.hotkeysEnabled else { return }
        let digits = [kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3, kVK_ANSI_4, kVK_ANSI_5,
                      kVK_ANSI_6, kVK_ANSI_7, kVK_ANSI_8, kVK_ANSI_9]
        for (index, key) in digits.enumerated() {
            center.register(owner: id, keyCode: key, modifiers: controlKey | optionKey | shiftKey) { [weak self] in
                self?.launch(at: index)
            }
        }
    }

    // MARK: Actions

    var workspaces: [Workspace] { store.settings.workspaces.workspaces }

    func launch(at index: Int) {
        guard workspaces.indices.contains(index) else { return }
        launch(workspaces[index])
    }

    func launch(_ workspace: Workspace) {
        guard Permissions.shared.isTrusted else {
            message = L("Workspaces potrzebuje dostępu Accessibility, tak jak Zones.",
                        "Workspaces needs Accessibility access, like Zones.")
            Permissions.shared.request()
            return
        }
        message = L("Otwieram „\(workspace.name)”…", "Opening “\(workspace.name)”…")
        runner.launch(workspace) { [weak self] text in self?.message = text }
    }

    /// Saves the windows on screen now as a new workspace.
    @discardableResult
    func captureNew() -> Workspace? {
        guard Permissions.shared.isTrusted else {
            Permissions.shared.request()
            return nil
        }
        let workspace = runner.capture(name: WorkspacePlanner.nextName(existing: workspaces))
        store.settings.workspaces.workspaces.append(workspace)
        message = L("Zapisano „\(workspace.name)”: \(workspace.apps.count) aplikacji.",
                    "Saved “\(workspace.name)”: \(workspace.apps.count) apps.")
        return workspace
    }

    /// Replaces a workspace's apps and layouts with the windows on screen now (keeps name and options).
    func recapture(_ id: UUID) {
        guard Permissions.shared.isTrusted,
              let index = workspaces.firstIndex(where: { $0.id == id }) else { return }
        let fresh = runner.capture(name: workspaces[index].name)
        store.settings.workspaces.workspaces[index].apps = fresh.apps
        store.settings.workspaces.workspaces[index].layouts = fresh.layouts
    }

    func delete(_ id: UUID) {
        store.settings.workspaces.workspaces.removeAll { $0.id == id }
    }

    func move(_ id: UUID, by offset: Int) {
        var list = store.settings.workspaces.workspaces
        guard let from = list.firstIndex(where: { $0.id == id }) else { return }
        let to = from + offset
        guard list.indices.contains(to) else { return }
        list.swapAt(from, to)
        store.settings.workspaces.workspaces = list
    }

    func addApp(to id: UUID) {
        guard let index = workspaces.firstIndex(where: { $0.id == id }) else { return }
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.application]
        panel.allowsMultipleSelection = true
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        NSApp.activate(ignoringOtherApps: true)
        guard panel.runModal() == .OK else { return }
        let screens = WorkspaceRunner.currentScreens()
        for url in panel.urls {
            guard let bundle = Bundle(url: url), let bundleID = bundle.bundleIdentifier else { continue }
            let name = FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: "")
            store.settings.workspaces.workspaces[index].apps.append(
                WorkspaceApp(bundleID: bundleID, name: name, screenID: screens.first?.id, screenIndex: 0, placement: .keep))
        }
    }

    /// Zones of the layout this app's window will use (for the placement picker).
    func zoneCount(for app: WorkspaceApp, in workspace: Workspace) -> Int {
        let zones = store.settings.zones
        if let screenID = app.screenID, let layoutID = workspace.layouts[screenID],
           let layout = zones.layouts.first(where: { $0.id == layoutID }) {
            return layout.zones.count
        }
        let screenID = app.screenID ?? ""
        return zones.layout(forScreenID: screenID, ultrawide: false).zones.count
    }

    // MARK: Views

    func makeSettingsView() -> AnyView {
        AnyView(WorkspacesSettingsView(store: store, module: self))
    }

    func makeMenuSection() -> AnyView? {
        AnyView(WorkspacesMenuSection(store: store, module: self))
    }
}

// MARK: - Menu bar section

struct WorkspacesMenuSection: View {
    @ObservedObject var store: SettingsStore
    @ObservedObject var module: WorkspacesModule

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(store.settings.workspaces.workspaces.prefix(9).enumerated()), id: \.element.id) { index, workspace in
                Button {
                    AppActions.closePopover()
                    module.launch(workspace)
                } label: {
                    HStack {
                        Label(workspace.name, systemImage: "play.fill")
                        Spacer()
                        KeyCap(keys: "⌃⌥⇧\(index + 1)")
                    }
                }
                .buttonStyle(GlassButtonStyle())
            }
            Button {
                module.captureNew()
            } label: {
                Label(L("Zapisz obecne okna jako obszar roboczy", "Save current windows as a workspace"),
                      systemImage: "square.and.arrow.down")
            }
            .buttonStyle(GlassButtonStyle())
        }
    }
}

// MARK: - Settings

struct WorkspacesSettingsView: View {
    @ObservedObject var store: SettingsStore
    @ObservedObject var module: WorkspacesModule

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 14) {
                IconBadge(symbol: module.symbol, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Workspaces").font(.system(size: 28, weight: .bold, design: .rounded))
                    Text(L("Zapisz aplikacje i miejsca ich okien w strefach, potem przywróć wszystko jednym skrótem.",
                           "Save your apps and where their windows sit in your zones, then bring it all back with one shortcut."))
                        .foregroundStyle(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                SectionTitle(text: L("Jak to działa", "How it works"))
                Group {
                    Text(L("1. Ułóż okna tak, jak lubisz (najwygodniej w strefach Zones).",
                           "1. Arrange your windows the way you like (easiest with Zones)."))
                    Text(L("2. Kliknij „Zapisz obecne okna”. Tessellarium zapamięta aplikacje, monitor, strefę i układ stref.",
                           "2. Click “Save current windows”. Tessellarium remembers the apps, monitor, zone and zone layout."))
                    Text(KeyLabels.format(L("3. Później naciśnij ⌃⌥⇧1…9 albo wybierz obszar z menu. Brakujące aplikacje się uruchomią, a okna wrócą na miejsca.",
                                            "3. Later press ⌃⌥⇧1…9 or pick the workspace in the menu. Missing apps start and windows go back into place.")))
                }
                .font(.callout)
                .fixedSize(horizontal: false, vertical: true)
                HStack {
                    Button {
                        module.captureNew()
                    } label: {
                        Label(L("Zapisz obecne okna", "Save current windows"), systemImage: "square.and.arrow.down")
                    }
                    .buttonStyle(GlassButtonStyle(prominent: true))
                    if let message = module.message {
                        Text(message).font(.callout).foregroundStyle(.secondary).lineLimit(2)
                    }
                }
                .padding(.top, 4)
            }
            .glassCard()

            if store.settings.workspaces.workspaces.isEmpty {
                Text(L("Nie masz jeszcze żadnego obszaru roboczego.", "You don't have any workspaces yet."))
                    .foregroundStyle(.secondary)
                    .glassCard()
            }

            ForEach(Array(store.settings.workspaces.workspaces.enumerated()), id: \.element.id) { index, workspace in
                WorkspaceCard(store: store, module: module, index: index, workspaceID: workspace.id)
            }

            VStack(alignment: .leading, spacing: 6) {
                SettingRow(title: L("Skróty klawiszowe", "Keyboard shortcuts"),
                           subtitle: KeyLabels.format(L("⌃⌥⇧1…9 otwiera obszar roboczy 1…9", "⌃⌥⇧1…9 opens workspace 1…9"))) {
                    Toggle("", isOn: $store.settings.workspaces.hotkeysEnabled)
                        .toggleStyle(.switch)
                        .labelsHidden()
                        .onChange(of: store.settings.workspaces.hotkeysEnabled) { _, _ in
                            module.registerHotkeys()
                        }
                }
            }
            .glassCard()
        }
    }
}

private struct WorkspaceCard: View {
    @ObservedObject var store: SettingsStore
    let module: WorkspacesModule
    let index: Int
    let workspaceID: UUID

    private var position: Int? {
        store.settings.workspaces.workspaces.firstIndex { $0.id == workspaceID }
    }

    var body: some View {
        if let i = position {
            let workspace = store.settings.workspaces.workspaces[i]
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    if index < 9 { KeyCap(keys: "⌃⌥⇧\(index + 1)") }
                    TextField(L("Nazwa", "Name"), text: $store.settings.workspaces.workspaces[i].name)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 240)
                    Spacer()
                    Button { module.move(workspaceID, by: -1) } label: { Image(systemName: "arrow.up") }
                        .buttonStyle(GlassButtonStyle()).disabled(i == 0)
                    Button { module.move(workspaceID, by: 1) } label: { Image(systemName: "arrow.down") }
                        .buttonStyle(GlassButtonStyle()).disabled(i == store.settings.workspaces.workspaces.count - 1)
                    Button {
                        module.launch(workspace)
                    } label: {
                        Label(L("Otwórz", "Open"), systemImage: "play.fill")
                    }
                    .buttonStyle(GlassButtonStyle(prominent: true))
                }

                ForEach(workspace.apps) { app in
                    HStack(spacing: 10) {
                        if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: app.bundleID) {
                            Image(nsImage: NSWorkspace.shared.icon(forFile: url.path))
                                .resizable().frame(width: 20, height: 20)
                        } else {
                            Image(systemName: "questionmark.app").frame(width: 20, height: 20)
                        }
                        Text(app.name).frame(width: 170, alignment: .leading).lineLimit(1)
                        placementPicker(app: app, workspace: workspace, workspaceIndex: i)
                        Spacer()
                        Button {
                            store.settings.workspaces.workspaces[i].apps.removeAll { $0.id == app.id }
                        } label: {
                            Image(systemName: "minus.circle")
                        }
                        .buttonStyle(.borderless)
                        .help(L("Usuń z obszaru", "Remove from workspace"))
                    }
                    .font(.callout)
                }

                HStack(spacing: 8) {
                    Button(L("Dodaj aplikację…", "Add app…")) { module.addApp(to: workspaceID) }
                        .buttonStyle(GlassButtonStyle())
                    Button(L("Zastąp obecnymi oknami", "Replace with current windows")) { module.recapture(workspaceID) }
                        .buttonStyle(GlassButtonStyle())
                    Spacer()
                    Toggle(L("Ustaw układy stref", "Set zone layouts"), isOn: $store.settings.workspaces.workspaces[i].applyLayouts)
                    Toggle(L("Ukryj inne aplikacje", "Hide other apps"), isOn: $store.settings.workspaces.workspaces[i].hideOthers)
                    Button(role: .destructive) {
                        module.delete(workspaceID)
                    } label: {
                        Image(systemName: "trash")
                    }
                    .buttonStyle(GlassButtonStyle())
                    .help(L("Usuń obszar roboczy", "Delete workspace"))
                }
                .font(.callout)
            }
            .glassCard()
        }
    }

    @ViewBuilder
    private func placementPicker(app: WorkspaceApp, workspace: Workspace, workspaceIndex i: Int) -> some View {
        let count = module.zoneCount(for: app, in: workspace)
        var options: [WorkspacePlacement] = [.keep] + (0..<count).map { .zones([$0]) }
        let _ = { if !options.contains(app.placement) { options.append(app.placement) } }()
        Picker("", selection: Binding(
            get: { app.placement },
            set: { newValue in
                guard let a = store.settings.workspaces.workspaces[i].apps.firstIndex(where: { $0.id == app.id }) else { return }
                store.settings.workspaces.workspaces[i].apps[a].placement = newValue
            }
        )) {
            ForEach(options, id: \.self) { option in
                Text(WorkspacePlanner.describe(option)).tag(option)
            }
        }
        .labelsHidden()
        .frame(maxWidth: 300)
    }
}
