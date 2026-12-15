import SwiftUI

/// The popover shown from the menu bar icon.
struct MenuBarView: View {
    @ObservedObject var registry: ModuleRegistry
    @ObservedObject var store: SettingsStore
    @ObservedObject private var permissions = Permissions.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header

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
                    Label("Edytor układów", systemImage: "square.and.pencil")
                }
                .buttonStyle(GlassButtonStyle(prominent: true))

                Button {
                    AppActions.openSettings()
                } label: {
                    Image(systemName: "gearshape.fill")
                }
                .buttonStyle(GlassButtonStyle())
                .help("Ustawienia")

                Spacer()

                Button {
                    NSApp.terminate(nil)
                } label: {
                    Image(systemName: "power")
                }
                .buttonStyle(GlassButtonStyle())
                .help("Zakończ Tessellarium")
            }
        }
        .padding(16)
        .frame(width: 390)
    }

    private var header: some View {
        HStack(spacing: 12) {
            IconBadge(symbol: "square.grid.3x2.fill", size: 38)
            VStack(alignment: .leading, spacing: 1) {
                Text("Tessellarium")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                Text(permissions.isTrusted ? "Gotowe do pracy" : "Wymaga uprawnień Dostępności")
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
            Label("Nadaj uprawnienie Dostępności", systemImage: "hand.raised.fill")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.orange)
            Text("Bez niego Tessellarium nie może przesuwać okien. Włącz Tessellarium w Ustawieniach systemowych → Prywatność i ochrona → Dostępność.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Button("Poproś o dostęp") { Permissions.shared.request() }
                    .buttonStyle(GlassButtonStyle(prominent: true))
                Button("Otwórz Ustawienia") { Permissions.shared.openSystemSettings() }
                    .buttonStyle(GlassButtonStyle())
            }
        }
        .glassCard(padding: 12)
    }
}
