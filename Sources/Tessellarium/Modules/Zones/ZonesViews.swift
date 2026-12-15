import AppKit
import Carbon
import SwiftUI

/// Small preview of a layout.
struct LayoutThumbnail: View {
    let zones: [Zone]
    var aspect: CGFloat = 32.0 / 9.0
    var highlighted = false

    var body: some View {
        GeometryReader { geo in
            let rects = ZoneGeometry.rects(zones: zones, spacing: 2, in: CGRect(origin: .zero, size: geo.size))
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(Color.primary.opacity(0.06))
                ForEach(rects.indices, id: \.self) { index in
                    let rect = rects[index]
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(highlighted ? AnyShapeStyle(Theme.accent) : AnyShapeStyle(Color.primary.opacity(0.22)))
                        .frame(width: rect.width, height: rect.height)
                        .position(x: rect.midX, y: rect.midY)
                }
            }
        }
        .aspectRatio(aspect, contentMode: .fit)
    }
}

/// Quick per-monitor layout switcher in the menu bar popover.
struct ZonesMenuSection: View {
    @ObservedObject var store: SettingsStore
    let module: ZonesModule

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(NSScreen.screens, id: \.stableID) { screen in
                let active = module.layout(for: screen)
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: screen.isUltrawide ? "display" : "laptopcomputer")
                        Text(screen.localizedName).lineLimit(1)
                        Spacer()
                        Text(active.name).foregroundStyle(.secondary).lineLimit(1)
                    }
                    .font(.system(size: 11, weight: .semibold, design: .rounded))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(store.settings.zones.layouts) { layout in
                                let isActive = layout.id == active.id
                                Button {
                                    module.assign(layout, to: screen)
                                } label: {
                                    LayoutThumbnail(zones: layout.zones, aspect: screen.aspectRatio, highlighted: isActive)
                                        .frame(height: 30)
                                        .padding(5)
                                        .background(
                                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                                .fill(isActive ? Color.accentColor.opacity(0.18) : Color.primary.opacity(0.05))
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                                .strokeBorder(isActive ? Color.accentColor.opacity(0.6) : Color.clear, lineWidth: 1)
                                        )
                                }
                                .buttonStyle(.plain)
                                .help(layout.name)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
        }
    }
}

struct ZonesSettingsView: View {
    @ObservedObject var store: SettingsStore
    let module: ZonesModule

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 14) {
                IconBadge(symbol: module.symbol, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Zones").font(.system(size: 28, weight: .bold, design: .rounded))
                    Text("Dziel monitor na strefy i układaj w nich okna.").foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    AppActions.openEditor()
                } label: {
                    Label("Edytor układów", systemImage: "square.and.pencil")
                }
                .buttonStyle(GlassButtonStyle(prominent: true))
            }

            VStack(alignment: .leading, spacing: 6) {
                SectionTitle(text: "Układ na każdym monitorze")
                ForEach(NSScreen.screens, id: \.stableID) { screen in
                    SettingRow(title: screen.localizedName,
                               subtitle: "\(Int(screen.frame.width))×\(Int(screen.frame.height)) pt") {
                        Picker("", selection: Binding(
                            get: { module.layout(for: screen).id },
                            set: { newID in store.settings.zones.screenLayouts[screen.stableID] = newID }
                        )) {
                            ForEach(store.settings.zones.layouts) { layout in
                                Text(layout.name).tag(layout.id)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 220)
                    }
                }
            }
            .glassCard()

            VStack(alignment: .leading, spacing: 6) {
                SectionTitle(text: "Przeciąganie okien")
                SettingRow(title: "Klawisz pokazujący strefy",
                           subtitle: "Przytrzymaj go podczas przeciągania okna za pasek tytułu.") {
                    Picker("", selection: $store.settings.zones.dragModifier) {
                        ForEach(ModifierKey.allCases) { key in Text(key.title).tag(key) }
                    }
                    .labelsHidden()
                    .frame(width: 160)
                }
                SettingRow(title: "Klawisz łączenia stref",
                           subtitle: "Przytrzymaj dodatkowo i przeciągnij przez kilka stref, aby rozciągnąć okno.") {
                    Picker("", selection: $store.settings.zones.spanModifier) {
                        ForEach(ModifierKey.allCases) { key in Text(key.title).tag(key) }
                    }
                    .labelsHidden()
                    .frame(width: 160)
                }
                SettingRow(title: "Pokazuj strefy bez klawisza",
                           subtitle: "Strefy przy każdym przeciąganiu; klawisz je wtedy wyłącza.") {
                    Toggle("", isOn: $store.settings.zones.activateWithoutModifier)
                        .toggleStyle(.switch).labelsHidden()
                }
                SettingRow(title: "Numery stref na nakładce") {
                    Toggle("", isOn: $store.settings.zones.showZoneNumbers)
                        .toggleStyle(.switch).labelsHidden()
                }
                Text("Upuszczenie okna w przerwie między strefami rozciąga je na obie.")
                    .font(.caption).foregroundStyle(.secondary).padding(.top, 2)
            }
            .glassCard()

            VStack(alignment: .leading, spacing: 8) {
                SettingRow(title: "Skróty klawiszowe") {
                    Toggle("", isOn: $store.settings.zones.hotkeysEnabled)
                        .toggleStyle(.switch).labelsHidden()
                        .onChange(of: store.settings.zones.hotkeysEnabled) { _, _ in
                            module.registerHotkeys()
                        }
                }
                shortcut("⌃⌥ ← / →", "Przenieś okno do poprzedniej / następnej strefy (dalej: na kolejny monitor)")
                shortcut("⌃⌥⇧ ← / →", "Rozciągnij okno na sąsiednią strefę")
                shortcut("⌃⌥ 1 … 9", "Wrzuć okno do strefy o danym numerze")
                shortcut("⌃⌥ ↩", "Wypełnij cały ekran")
                shortcut("⌃⌥ E", "Otwórz edytor układów")
            }
            .glassCard()
        }
    }

    private func shortcut(_ keys: String, _ text: String) -> some View {
        HStack(spacing: 12) {
            KeyCap(keys: keys).frame(width: 110, alignment: .leading)
            Text(text).font(.system(size: 12)).foregroundStyle(.secondary)
            Spacer()
        }
    }
}
