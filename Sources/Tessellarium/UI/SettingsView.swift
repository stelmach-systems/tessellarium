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
            sidebarItem(id: "general", title: "Ogólne", symbol: "gearshape.fill",
                        colors: [Color.gray, Color(white: 0.45)])
            SectionTitle(text: "Moduły")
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
            Text("Ogólne").font(.system(size: 28, weight: .bold, design: .rounded))

            if permissions.isTrusted {
                Label("Uprawnienie Dostępności nadane", systemImage: "checkmark.seal.fill")
                    .foregroundStyle(Color.green)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .glassCard(padding: 12)
            } else {
                PermissionCard()
            }

            VStack(alignment: .leading, spacing: 6) {
                SectionTitle(text: "Aplikacja")
                SettingRow(title: "Uruchamiaj przy logowaniu",
                           subtitle: "Działa, gdy Tessellarium jest w folderze Aplikacje.") {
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
                SectionTitle(text: "Moduły")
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
                Text("Kolejne moduły (np. próbnik kolorów, „nie usypiaj”, szybki launcher) pojawią się tutaj.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
            .glassCard()

            Text("Ustawienia: \(store.fileURL.path)")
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
                IconBadge(symbol: "square.grid.3x2.fill", size: 64)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Tessellarium").font(.system(size: 30, weight: .bold, design: .rounded))
                    Text("Wersja \(version)").foregroundStyle(.secondary)
                }
            }
            Text("Zestaw narzędzi zwiększających produktywność na macOS. Pierwszy moduł, Zones, pozwala dzielić duże monitory na własne strefy i układać w nich okna jednym ruchem.")
                .fixedSize(horizontal: false, vertical: true)
                .glassCard()
        }
    }
}
