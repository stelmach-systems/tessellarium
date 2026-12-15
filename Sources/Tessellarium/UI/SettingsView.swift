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
            sidebarItem(id: "about", title: "O aplikacji", symbol: "info.circle.fill",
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
                Text(L("Kolejne moduły (np. próbnik kolorów, „nie usypiaj”, szybki launcher) pojawią się tutaj.", "More modules (e.g. a color picker, keep-awake, a quick launcher) will appear here."))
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
            Text(L("Zestaw narzędzi zwiększających produktywność na macOS. Pierwszy moduł, Zones, pozwala dzielić duże monitory na własne strefy i układać w nich okna jednym ruchem.", "A suite of productivity tools for macOS. The first module, Zones, splits large monitors into your own zones and arranges windows in them in one move."))
                .fixedSize(horizontal: false, vertical: true)
                .glassCard()
        }
    }
}
