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
            if Permissions.shared.isTrusted && !module.isTrackingDrags {
                Label(KeyLabels.format(L("Przeciąganie z ⇧ jeszcze nie działa. Wyłącz i włącz moduł albo uruchom aplikację ponownie.",
                        "Dragging with ⇧ is not active yet. Turn the module off and on, or restart the app.")),
                      systemImage: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(Color.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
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

                    let shown = ZoneLayout.menuSelection(from: store.settings.zones.layouts, active: active.id)
                    // Wraps into rows, so nothing is ever cut off at the edge.
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: screen.aspectRatio > 2 ? 104 : 64, maximum: 140), spacing: 8)],
                              alignment: .leading, spacing: 8) {
                        ForEach(shown) { layout in
                            let isActive = layout.id == active.id
                            Button {
                                module.assign(layout, to: screen)
                            } label: {
                                LayoutThumbnail(zones: layout.zones, aspect: screen.aspectRatio, highlighted: isActive)
                                    .frame(height: 30)
                                    .frame(maxWidth: .infinity)
                                    .padding(5)
                                    .background(
                                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                                            .fill(isActive ? Color.accentColor.opacity(0.18) : Color.primary.opacity(0.05))
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                                            .strokeBorder(isActive ? Color.accentColor.opacity(0.6) : Color.clear, lineWidth: 1)
                                    )
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .help(layout.name)
                        }
                    }

                    if store.settings.zones.layouts.count > shown.count {
                        Menu {
                            ForEach(store.settings.zones.layouts) { layout in
                                Button {
                                    module.assign(layout, to: screen)
                                } label: {
                                    if layout.id == active.id {
                                        Label(layout.name, systemImage: "checkmark")
                                    } else {
                                        Text((layout.favorite ? "★ " : "") + layout.name)
                                    }
                                }
                            }
                            Divider()
                            Button(L("Ulubione i kolejność ustawisz w edytorze układów…", "Set favourites and order in the layout editor…")) {
                                AppActions.openEditor()
                            }
                        } label: {
                            Text(L("Wszystkie układy (\(store.settings.zones.layouts.count))",
                                   "All layouts (\(store.settings.zones.layouts.count))"))
                                .font(.caption)
                        }
                        .menuStyle(.borderlessButton)
                        .fixedSize()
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
                    Text(L("Dziel monitor na strefy i układaj w nich okna.", "Split your monitor into zones and arrange windows in them.")).foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    AppActions.openEditor()
                } label: {
                    Label(L("Edytor układów", "Layout editor"), systemImage: "square.and.pencil")
                }
                .buttonStyle(GlassButtonStyle(prominent: true))
            }

            VStack(alignment: .leading, spacing: 6) {
                SectionTitle(text: L("Układ na każdym monitorze", "Layout on each monitor"))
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
                SectionTitle(text: L("Przeciąganie okien", "Dragging windows"))
                SettingRow(title: L("Klawisz pokazujący strefy", "Key that shows zones"),
                           subtitle: L("Przytrzymaj go podczas przeciągania okna za pasek tytułu.", "Hold it while dragging a window by its title bar.")) {
                    Picker("", selection: $store.settings.zones.dragModifier) {
                        ForEach(ModifierKey.allCases) { key in Text(key.title).tag(key) }
                    }
                    .labelsHidden()
                    .frame(width: 160)
                }
                SettingRow(title: L("Klawisz łączenia stref", "Key for spanning zones"),
                           subtitle: L("Przytrzymaj dodatkowo i przeciągnij przez kilka stref, aby rozciągnąć okno.", "Also hold it and drag across several zones to stretch the window.")) {
                    Picker("", selection: $store.settings.zones.spanModifier) {
                        ForEach(ModifierKey.allCases) { key in Text(key.title).tag(key) }
                    }
                    .labelsHidden()
                    .frame(width: 160)
                }
                SettingRow(title: L("Pokazuj strefy bez klawisza", "Show zones without a key"),
                           subtitle: L("Strefy przy każdym przeciąganiu; klawisz je wtedy wyłącza.", "Zones on every drag; the key then turns them off.")) {
                    Toggle("", isOn: $store.settings.zones.activateWithoutModifier)
                        .toggleStyle(.switch).labelsHidden()
                }
                SettingRow(title: L("Numery stref na nakładce", "Zone numbers on the overlay")) {
                    Toggle("", isOn: $store.settings.zones.showZoneNumbers)
                        .toggleStyle(.switch).labelsHidden()
                }
                Text(L("Upuszczenie okna w przerwie między strefami rozciąga je na obie.", "Dropping a window in the gap between zones spans both."))
                    .font(.caption).foregroundStyle(.secondary).padding(.top, 2)
            }
            .glassCard()

            VStack(alignment: .leading, spacing: 8) {
                SettingRow(title: L("Skróty klawiszowe", "Keyboard shortcuts")) {
                    Toggle("", isOn: $store.settings.zones.hotkeysEnabled)
                        .toggleStyle(.switch).labelsHidden()
                        .onChange(of: store.settings.zones.hotkeysEnabled) { _, _ in
                            module.registerHotkeys()
                        }
                }
                shortcut("⌃⌥ ← / →", L("Przenieś okno do poprzedniej / następnej strefy (dalej: na kolejny monitor)", "Move the window to the previous / next zone (then to the next monitor)"))
                shortcut("⌃⌥⇧ ← / →", L("Rozciągnij okno na sąsiednią strefę", "Stretch the window over the neighbouring zone"))
                shortcut("⌃⌥ 1 … 9", L("Wrzuć okno do strefy o danym numerze", "Put the window into the zone with that number"))
                shortcut("⌃⌥ ↩", L("Wypełnij cały ekran", "Fill the whole screen"))
                shortcut("⌃⌥ E", L("Otwórz edytor układów", "Open the layout editor"))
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
