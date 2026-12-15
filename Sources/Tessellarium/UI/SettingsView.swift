import SwiftUI
import ServiceManagement

struct SettingsView: View {
    @ObservedObject var registry: ModuleRegistry
    @ObservedObject var store: SettingsStore
    @State private var selection = "general"

    var body: some View {
        HStack(spacing: 0) {
            sidebar
                .frame(width: 220)
            Rectangle().fill(Color.white.opacity(0.08)).frame(width: 1)
            ScrollView {
                detail
                    .padding(28)
                    .padding(.top, 18)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(minWidth: 820, minHeight: 560)
        .background(AuroraBackground())
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Tessellarium")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .padding(.horizontal, 10)
                .padding(.bottom, 10)
            sidebarItem(id: "general", title: L("Ogólne", "General"), symbol: "gearshape.fill",
                        colors: [Color.gray, Color(white: 0.45)])
            SectionTitle(text: L("Moduły", "Modules"))
                .padding(.horizontal, 10)
                .padding(.top, 14)
                .padding(.bottom, 4)
            ForEach(registry.modules.indices, id: \.self) { index in
                let module = registry.modules[index]
                sidebarItem(id: module.id, title: module.name, symbol: module.symbol, colors: Theme.accentColors)
            }
            Spacer()
            sidebarItem(id: "about", title: L("O aplikacji", "About"), symbol: "info.circle.fill",
                        colors: [Color(red: 0.2, green: 0.75, blue: 0.6), Color(red: 0.1, green: 0.55, blue: 0.75)])
        }
        .padding(.top, 44)
        .padding(.horizontal, 12)
        .padding(.bottom, 16)
    }

    private func sidebarItem(id: String, title: String, symbol: String, colors: [Color]) -> some View {
        let selected = selection == id
        return Button {
            selection = id
        } label: {
            HStack(spacing: 10) {
                IconBadge(symbol: symbol, colors: colors, size: 24)
                Text(title).font(.system(size: 13, weight: .medium))
                Spacer()
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(selected ? Color.accentColor.opacity(0.22) : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var detail: some View {
        switch selection {
        case "general":
            GeneralSettingsView(registry: registry, store: store)
        case "about":
            AboutView()
        default:
            if let module = registry.module(id: selection) {
                module.makeSettingsView()
            }
        }
    }
}

struct GeneralSettingsView: View {
    @ObservedObject var registry: ModuleRegistry
    @ObservedObject var store: SettingsStore
    @ObservedObject private var permissions = Permissions.shared
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(L("Ogólne", "General")).font(.system(size: 28, weight: .bold, design: .rounded))

            if permissions.isTrusted {
                Label(L("Uprawnienie Dostępności nadane", "Accessibility permission granted"), systemImage: "checkmark.seal.fill")
                    .foregroundStyle(Color.green)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .glassCard(padding: 12)
            } else {
                PermissionCard()
            }

            VStack(alignment: .leading, spacing: 6) {
                SectionTitle(text: L("Aplikacja", "App"))
                SettingRow(title: L("Język interfejsu", "Interface language")) {
                    Picker("", selection: $store.settings.language) {
                        ForEach(AppLanguage.allCases) { language in
                            Text(language.title).tag(language)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 160)
                }
                SettingRow(title: L("Jak pokazywać klawisze", "Show keys as"),
                           subtitle: L("⌃ = Ctrl, ⌥ = Option (Alt), ⇧ = Shift, ⌘ = Cmd (Win na klawiaturze PC)",
                                       "⌃ = Ctrl, ⌥ = Option (Alt), ⇧ = Shift, ⌘ = Cmd (Win on a PC keyboard)")) {
                    Picker("", selection: $store.settings.keyLabels) {
                        ForEach(KeyLabelStyle.allCases) { style in
                            Text(style.title).tag(style)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 260)
                }
                SettingRow(title: L("Uruchamiaj przy logowaniu", "Open at login"),
                           subtitle: L("Działa, gdy Tessellarium jest w folderze Aplikacje.", "Works when Tessellarium is in the Applications folder.")) {
                    Toggle("", isOn: $launchAtLogin)
                        .toggleStyle(.switch)
                        .labelsHidden()
                        .onChange(of: launchAtLogin) { _, enabled in
                            setLaunchAtLogin(enabled)
                        }
                }
            }
            .glassCard()

            UpdateSettingsSection(store: store)

            VStack(alignment: .leading, spacing: 6) {
                SectionTitle(text: L("Moduły", "Modules"))
                ForEach(registry.modules.indices, id: \.self) { index in
                    let module = registry.modules[index]
                    SettingRow(title: module.name, subtitle: module.summary) {
                        Toggle("", isOn: Binding(
                            get: { registry.isEnabled(module) },
                            set: { registry.setEnabled(module, $0) }
                        ))
                        .toggleStyle(.switch)
                        .labelsHidden()
                    }
                }
                Text(L("Kolejne moduły (obszary robocze: zestawy aplikacji rozkładane w strefy) pojawią się tutaj.", "More modules (workspaces: app sets laid out into zones) will appear here."))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
            .glassCard()

            Text(L("Ustawienia: \(store.fileURL.path)", "Settings file: \(store.fileURL.path)"))
                .font(.caption2)
                .foregroundStyle(.secondary)
                .textSelection(.enabled)
        }
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            launchAtLogin = SMAppService.mainApp.status == .enabled
        }
    }
}

struct UpdateSettingsSection: View {
    @ObservedObject var store: SettingsStore
    @ObservedObject private var updates = UpdateChecker.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionTitle(text: L("Aktualizacje", "Updates"))
            SettingRow(title: L("Sprawdzaj automatycznie", "Check automatically"),
                       subtitle: L("Raz dziennie pyta GitHub o najnowszą wersję. Nic nie instaluje samo.",
                                   "Asks GitHub for the latest version once a day. Never installs anything by itself.")) {
                Toggle("", isOn: $store.settings.updates.automaticChecks)
                    .toggleStyle(.switch)
                    .labelsHidden()
            }
            SettingRow(title: L("Powiadomienie macOS", "macOS notification"),
                       subtitle: L("Jedno powiadomienie na każdą nową wersję.", "One notification for each new version.")) {
                Toggle("", isOn: $store.settings.updates.notify)
                    .toggleStyle(.switch)
                    .labelsHidden()
            }
            HStack(spacing: 10) {
                Button {
                    Task { await updates.check(userInitiated: true) }
                } label: {
                    Label(L("Sprawdź teraz", "Check now"), systemImage: "arrow.triangle.2.circlepath")
                }
                .buttonStyle(GlassButtonStyle())
                .disabled(updates.state == .checking)

                if updates.state == .checking {
                    ProgressView().controlSize(.small)
                }
                Text(statusText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                if let update = updates.available {
                    Button(L("Pobierz \(update.version)", "Download \(update.version)")) {
                        updates.openReleasePage()
                    }
                    .buttonStyle(GlassButtonStyle(prominent: true))
                }
            }
            .padding(.top, 4)
        }
        .glassCard()
    }

    private var statusText: String {
        if let update = updates.available {
            return L("Dostępna wersja \(update.version)", "Version \(update.version) is available")
        }
        switch updates.state {
        case .checking: return L("Sprawdzam…", "Checking…")
        case .upToDate: return L("Masz najnowszą wersję (\(UpdateChecker.currentVersion)).", "You're up to date (\(UpdateChecker.currentVersion)).")
        case .noReleases: return L("Na GitHubie nie ma jeszcze wydań.", "No releases on GitHub yet.")
        case .failed(let message): return message
        case .idle:
            guard let last = store.settings.updates.lastCheck else {
                return L("Wersja \(UpdateChecker.currentVersion)", "Version \(UpdateChecker.currentVersion)")
            }
            let when = last.formatted(date: .abbreviated, time: .shortened)
            return L("Ostatnio sprawdzono: \(when)", "Last checked: \(when)")
        }
    }
}

struct AboutView: View {
    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 16) {
                AppIconView(size: 72)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Tessellarium").font(.system(size: 30, weight: .bold, design: .rounded))
                    Text(L("Wersja \(version)", "Version \(version)")).foregroundStyle(.secondary)
                }
            }
            Text(L("Zestaw narzędzi zwiększających produktywność na macOS. Zones dzieli duże monitory na własne strefy i układa w nich okna jednym ruchem. Keyboard Manager przemapowuje klawisze i skróty, np. tak, by działały jak na Windowsie. Mouse Utilities pomaga znaleźć kursor i pokazuje kliknięcia. Always On Top przypina okno nad innymi. PowerRename zmienia nazwy wielu plików naraz.", "A suite of productivity tools for macOS. Zones splits large monitors into your own zones and arranges windows in them in one move. Keyboard Manager remaps keys and shortcuts, for example to work as on Windows. Mouse Utilities finds the pointer and shows your clicks. Always On Top pins a window above the others. PowerRename renames many files at once."))
                .fixedSize(horizontal: false, vertical: true)
                .glassCard()
        }
    }
}
