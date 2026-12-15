import SwiftUI

/// The popover shown from the menu bar icon.
struct MenuBarView: View {
    @ObservedObject var registry: ModuleRegistry
    @ObservedObject var store: SettingsStore
    @ObservedObject private var permissions = Permissions.shared
    @ObservedObject private var updates = UpdateChecker.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header

            if let update = updates.available {
                UpdateCard(update: update)
            }

            if !permissions.isTrusted {
                PermissionCard()
            }

            ForEach(registry.modules.indices, id: \.self) { index in
                moduleCard(registry.modules[index])
            }

            HStack(spacing: 8) {
                Button {
                    AppActions.openEditor()
                } label: {
                    Label(L("Edytor układów", "Layout editor"), systemImage: "square.and.pencil")
                }
                .buttonStyle(GlassButtonStyle(prominent: true))

                Button {
                    AppActions.openSettings()
                } label: {
                    Image(systemName: "gearshape.fill")
                }
                .buttonStyle(GlassButtonStyle())
                .help(L("Ustawienia", "Settings"))

                Spacer()

                Button {
                    NSApp.terminate(nil)
                } label: {
                    Image(systemName: "power")
                }
                .buttonStyle(GlassButtonStyle())
                .help(L("Zakończ Tessellarium", "Quit Tessellarium"))
            }
        }
        .padding(16)
        .frame(width: 390)
    }

    private var header: some View {
        HStack(spacing: 12) {
            AppIconView(size: 40)
            VStack(alignment: .leading, spacing: 1) {
                Text("Tessellarium")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                Text(permissions.isTrusted ? L("Gotowe do pracy", "Ready") : L("Wymaga uprawnień Dostępności", "Needs Accessibility permission"))
                    .font(.caption)
                    .foregroundStyle(permissions.isTrusted ? Color.secondary : Color.orange)
            }
            Spacer()
        }
    }

    private func moduleCard(_ module: any TessellariumModule) -> some View {
        let enabled = registry.isEnabled(module)
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                IconBadge(symbol: module.symbol, size: 28)
                VStack(alignment: .leading, spacing: 1) {
                    Text(module.name).font(.system(size: 14, weight: .semibold, design: .rounded))
                    Text(module.summary).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                }
                Spacer()
                Toggle("", isOn: Binding(
                    get: { registry.isEnabled(module) },
                    set: { registry.setEnabled(module, $0) }
                ))
                .toggleStyle(.switch)
                .labelsHidden()
                .controlSize(.small)
            }
            if enabled, let section = module.makeMenuSection() {
                section
            }
        }
        .glassCard(padding: 12)
    }
}

struct PermissionCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(L("Nadaj uprawnienie Dostępności", "Grant Accessibility permission"), systemImage: "hand.raised.fill")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.orange)
            Text(L("Bez niego Tessellarium nie może przesuwać okien. Włącz Tessellarium w Ustawieniach systemowych → Prywatność i ochrona → Dostępność.", "Without it Tessellarium cannot move windows. Turn on Tessellarium in System Settings → Privacy & Security → Accessibility."))
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Button(L("Poproś o dostęp", "Request access")) { Permissions.shared.request() }
                    .buttonStyle(GlassButtonStyle(prominent: true))
                Button(L("Otwórz Ustawienia", "Open Settings")) { Permissions.shared.openSystemSettings() }
                    .buttonStyle(GlassButtonStyle())
            }
        }
        .glassCard(padding: 12)
    }
}

/// Shown at the top of the menu when a newer release exists on GitHub.
struct UpdateCard: View {
    let update: AvailableUpdate

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(L("Dostępna wersja \(update.version)", "Version \(update.version) is available"),
                  systemImage: "arrow.down.circle.fill")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.accentColors[0])
            Text(L("Masz \(UpdateChecker.currentVersion). Nowa wersja czeka na GitHubie.",
                   "You have \(UpdateChecker.currentVersion). The new version is waiting on GitHub."))
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if !update.notes.isEmpty {
                Text(update.notes)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack {
                Button(L("Pobierz", "Download")) {
                    UpdateChecker.shared.openReleasePage()
                    AppActions.closePopover()
                }
                .buttonStyle(GlassButtonStyle(prominent: true))
                Button(L("Pomiń tę wersję", "Skip this version")) {
                    UpdateChecker.shared.skipAvailableVersion()
                }
                .buttonStyle(GlassButtonStyle())
            }
        }
        .glassCard(padding: 12)
    }
}
