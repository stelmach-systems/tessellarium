import AppKit
import SwiftUI

struct LayoutEditorView: View {
    @ObservedObject var store: SettingsStore
    @State private var selectedLayoutID: UUID?
    @State private var selectedZoneID: UUID?
    @State private var previewScreenID = ""
    @State private var showTemplates = false
    @State private var search = ""
    @State private var onlyFavorites = false
    @State private var dropTargetID: UUID?

    private var layouts: [ZoneLayout] { store.settings.zones.layouts }

    private var previewScreen: NSScreen? {
        NSScreen.screens.first { $0.stableID == previewScreenID } ?? NSScreen.main
    }

    private var previewAspect: CGFloat { previewScreen?.aspectRatio ?? 16.0 / 10.0 }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
                .frame(width: 260)
            Rectangle().fill(Color.white.opacity(0.08)).frame(width: 1)
            Group {
                if let id = selectedLayoutID, layouts.contains(where: { $0.id == id }) {
                    LayoutDetailView(
                        store: store,
                        layoutID: id,
                        layout: binding(for: id),
                        selectedZoneID: $selectedZoneID,
                        previewScreenID: $previewScreenID,
                        aspect: previewAspect
                    )
                } else {
                    VStack(spacing: 10) {
                        Image(systemName: "rectangle.split.3x1").font(.system(size: 40))
                        Text(L("Wybierz albo utwórz układ", "Select or create a layout")).foregroundStyle(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minWidth: 980, minHeight: 620)
        .background(AuroraBackground())
        .sheet(isPresented: $showTemplates) {
            TemplatePicker(aspect: previewAspect) { layout in
                store.settings.zones.layouts.append(layout)
                selectedLayoutID = layout.id
                selectedZoneID = nil
            }
        }
        .onAppear {
            if selectedLayoutID == nil { selectedLayoutID = layouts.first?.id }
            if previewScreenID.isEmpty {
                let preferred = NSScreen.screens.first(where: { $0.isUltrawide }) ?? NSScreen.main
                previewScreenID = preferred?.stableID ?? ""
            }
        }
    }

    // MARK: Sidebar

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L("Układy", "Layouts"))
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .padding(.top, 34)

            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField(L("Szukaj", "Search"), text: $search)
                    .textFieldStyle(.plain)
                Button {
                    onlyFavorites.toggle()
                } label: {
                    Image(systemName: onlyFavorites ? "star.fill" : "star")
                        .foregroundStyle(onlyFavorites ? Color.yellow : Color.secondary)
                }
                .buttonStyle(.plain)
                .help(L("Pokaż tylko ulubione", "Show favourites only"))
            }
            .padding(8)
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.primary.opacity(0.06)))

            Text(L("★ = widoczny w menu. Przeciągnij, żeby zmienić kolejność.", "★ = shown in the menu. Drag to reorder."))
                .font(.caption2)
                .foregroundStyle(.secondary)

            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(visibleLayouts) { layout in
                        layoutRow(layout)
                    }
                }
                .padding(.vertical, 4)
            }

            HStack(spacing: 8) {
                Button {
                    showTemplates = true
                } label: {
                    Label(L("Nowy", "New"), systemImage: "plus")
                }
                .buttonStyle(GlassButtonStyle(prominent: true))

                Button {
                    duplicateSelected()
                } label: {
                    Image(systemName: "plus.square.on.square")
                }
                .buttonStyle(GlassButtonStyle())
                .help(L("Duplikuj", "Duplicate"))
                .disabled(selectedLayoutID == nil)

                Button {
                    deleteSelected()
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(GlassButtonStyle())
                .help(L("Usuń układ", "Delete layout"))
                .disabled(layouts.count <= 1)
            }
        }
        .padding(16)
    }

    private var visibleLayouts: [ZoneLayout] {
        let query = search.trimmingCharacters(in: .whitespaces)
        return layouts.filter { layout in
            (!onlyFavorites || layout.favorite)
                && (query.isEmpty || layout.name.localizedCaseInsensitiveContains(query))
        }
    }

    private func layoutRow(_ layout: ZoneLayout) -> some View {
        let selected = layout.id == selectedLayoutID
        let usedOn = NSScreen.screens.filter {
            store.settings.zones.layout(forScreenID: $0.stableID, ultrawide: $0.isUltrawide).id == layout.id
        }
        let isDropTarget = dropTargetID == layout.id
        return VStack(alignment: .leading, spacing: 8) {
                LayoutThumbnail(zones: layout.zones, aspect: previewAspect, highlighted: selected)
                    .frame(height: 46)
                    .frame(maxWidth: .infinity)
                HStack {
                    Button {
                        toggleFavorite(layout.id)
                    } label: {
                        Image(systemName: layout.favorite ? "star.fill" : "star")
                            .foregroundStyle(layout.favorite ? Color.yellow : Color.secondary)
                    }
                    .buttonStyle(.plain)
                    .help(layout.favorite ? L("Usuń z menu", "Remove from menu") : L("Pokaż w menu", "Show in menu"))
                    Text(layout.name)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .lineLimit(1)
                    Spacer()
                    Text("\(layout.zones.count)")
                        .font(.caption2.monospacedDigit())
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color.primary.opacity(0.08)))
                }
                if !usedOn.isEmpty {
                    Label(usedOn.map(\.localizedName).joined(separator: ", "), systemImage: "display")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(selected ? Color.accentColor.opacity(0.18) : Color.white.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(isDropTarget ? Color.accentColor : (selected ? Color.accentColor.opacity(0.6) : Color.white.opacity(0.12)),
                                  lineWidth: isDropTarget ? 2 : 1)
            )
            .contentShape(Rectangle())
            .onTapGesture {
                selectedLayoutID = layout.id
                selectedZoneID = nil
            }
            .draggable(layout.id.uuidString)
            .dropDestination(for: String.self) { items, _ in
                guard let raw = items.first, let moving = UUID(uuidString: raw) else { return false }
                ZoneLayout.move(moving, onto: layout.id, in: &store.settings.zones.layouts)
                return true
            } isTargeted: { targeted in
                dropTargetID = targeted ? layout.id : (dropTargetID == layout.id ? nil : dropTargetID)
            }
            .contextMenu {
                Button(layout.favorite ? L("Usuń z menu", "Remove from menu") : L("Pokaż w menu (★)", "Show in menu (★)")) {
                    toggleFavorite(layout.id)
                }
                Divider()
                Button(L("Przenieś na początek", "Move to top")) { move(layout.id, to: .top) }
                Button(L("Przenieś wyżej", "Move up")) { move(layout.id, to: .up) }
                Button(L("Przenieś niżej", "Move down")) { move(layout.id, to: .down) }
                Button(L("Przenieś na koniec", "Move to bottom")) { move(layout.id, to: .bottom) }
            }
    }

    private enum MoveTarget { case top, up, down, bottom }

    private func move(_ id: UUID, to target: MoveTarget) {
        var list = store.settings.zones.layouts
        guard let index = list.firstIndex(where: { $0.id == id }) else { return }
        let item = list.remove(at: index)
        let destination: Int
        switch target {
        case .top: destination = 0
        case .up: destination = max(0, index - 1)
        case .down: destination = min(list.count, index + 1)
        case .bottom: destination = list.count
        }
        list.insert(item, at: destination)
        store.settings.zones.layouts = list
    }

    private func toggleFavorite(_ id: UUID) {
        if let index = store.settings.zones.layouts.firstIndex(where: { $0.id == id }) {
            store.settings.zones.layouts[index].favorite.toggle()
        }
    }

    // MARK: Actions

    private func binding(for id: UUID) -> Binding<ZoneLayout> {
        Binding(
            get: { store.settings.zones.layouts.first { $0.id == id } ?? ZoneLayout.empty },
            set: { newValue in
                if let index = store.settings.zones.layouts.firstIndex(where: { $0.id == id }) {
                    store.settings.zones.layouts[index] = newValue
                }
            }
        )
    }

    private func duplicateSelected() {
        guard let id = selectedLayoutID,
              let index = layouts.firstIndex(where: { $0.id == id }) else { return }
        let copy = layouts[index].duplicated()
        store.settings.zones.layouts.insert(copy, at: index + 1)
        selectedLayoutID = copy.id
        selectedZoneID = nil
    }

    private func deleteSelected() {
        guard let id = selectedLayoutID, layouts.count > 1,
              let index = layouts.firstIndex(where: { $0.id == id }) else { return }
        selectedLayoutID = nil
        selectedZoneID = nil
        store.settings.zones.layouts.remove(at: index)
        store.settings.zones.screenLayouts = store.settings.zones.screenLayouts.filter { $0.value != id }
        selectedLayoutID = layouts[min(index, layouts.count - 1)].id
    }
}

struct LayoutDetailView: View {
    @ObservedObject var store: SettingsStore
    let layoutID: UUID
    @Binding var layout: ZoneLayout
    @Binding var selectedZoneID: UUID?
    @Binding var previewScreenID: String
    let aspect: CGFloat

    private var selectedIndex: Int? {
        guard let id = selectedZoneID else { return nil }
        return layout.zones.firstIndex { $0.id == id }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            toolbar

            ZoneCanvas(layout: $layout, selection: $selectedZoneID, aspect: aspect)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(alignment: .top, spacing: 16) {
                inspector
                screensCard
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(24)
        .padding(.top, 14)
    }

    // MARK: Toolbar

    private var toolbar: some View {
        HStack(spacing: 8) {
            TextField(L("Nazwa układu", "Layout name"), text: $layout.name)
                .textFieldStyle(.plain)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .frame(maxWidth: 360)
            Spacer()
            Button {
                addZone()
            } label: {
                Label(L("Strefa", "Zone"), systemImage: "plus")
            }
            .buttonStyle(GlassButtonStyle(prominent: true))
            .help(L("Dodaj strefę", "Add zone"))

            Button {
                split(sideBySide: true)
            } label: {
                Image(systemName: "rectangle.split.2x1")
            }
            .buttonStyle(GlassButtonStyle())
            .help(L("Podziel zaznaczoną strefę na dwie kolumny", "Split the selected zone into two columns"))
            .disabled(selectedIndex == nil)

            Button {
                split(sideBySide: false)
            } label: {
                Image(systemName: "rectangle.split.1x2")
            }
            .buttonStyle(GlassButtonStyle())
            .help(L("Podziel zaznaczoną strefę na dwa wiersze", "Split the selected zone into two rows"))
            .disabled(selectedIndex == nil)

            Button {
                renumber()
            } label: {
                Image(systemName: "list.number")
            }
            .buttonStyle(GlassButtonStyle())
            .help(L("Ponumeruj strefy od lewej do prawej", "Number zones from left to right"))

            Button {
                deleteZone()
            } label: {
                Image(systemName: "trash")
            }
            .buttonStyle(GlassButtonStyle())
            .help(L("Usuń zaznaczoną strefę", "Delete the selected zone"))
            .disabled(selectedIndex == nil)
        }
    }

    // MARK: Inspector

    private var inspector: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let index = selectedIndex {
                SectionTitle(text: L("Strefa \(index + 1)", "Zone \(index + 1)"))
                HStack(spacing: 10) {
                    percentField("X %", \.x)
                    percentField("Y %", \.y)
                    percentField(L("Szer. %", "Width %"), \.w)
                    percentField(L("Wys. %", "Height %"), \.h)
                }
            } else {
                SectionTitle(text: L("Strefa", "Zone"))
                Text(L("Kliknij strefę, aby ją zaznaczyć. Przeciągaj, żeby przesunąć; ciągnij za narożniki, żeby zmienić rozmiar. Krawędzie przyciągają się do siebie.", "Click a zone to select it. Drag to move it; drag the corners to resize. Edges snap to each other."))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Divider().opacity(0.4)
            HStack {
                Text(L("Odstęp", "Spacing"))
                    .font(.system(size: 12, weight: .medium))
                Slider(value: $layout.spacing, in: 0...40, step: 1)
                Text("\(Int(layout.spacing)) pt")
                    .font(.caption.monospacedDigit())
                    .frame(width: 40, alignment: .trailing)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(padding: 14)
    }

    private func percentField(_ title: String, _ keyPath: WritableKeyPath<Zone, Double>) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.caption2).foregroundStyle(.secondary)
            TextField("", value: zoneBinding(keyPath), format: .number.precision(.fractionLength(0...1)))
                .textFieldStyle(.roundedBorder)
                .frame(width: 70)
        }
    }

    private func zoneBinding(_ keyPath: WritableKeyPath<Zone, Double>) -> Binding<Double> {
        Binding(
            get: {
                guard let index = selectedIndex else { return 0 }
                return layout.zones[index][keyPath: keyPath] * 100
            },
            set: { value in
                guard let index = selectedIndex else { return }
                layout.zones[index][keyPath: keyPath] = min(max(value / 100, 0), 1)
                layout.kind = .canvas
            }
        )
    }

    // MARK: Screens

    private var screensCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(text: L("Monitory", "Monitors"))
            HStack {
                Text(L("Podgląd proporcji", "Preview proportions")).font(.system(size: 12, weight: .medium))
                Spacer()
                Picker("", selection: $previewScreenID) {
                    ForEach(NSScreen.screens, id: \.stableID) { screen in
                        Text(screen.localizedName).tag(screen.stableID)
                    }
                }
                .labelsHidden()
                .frame(width: 200)
            }
            HStack(spacing: 8) {
                Text(L("Użyj na:", "Use on:")).font(.system(size: 12, weight: .medium))
                ForEach(NSScreen.screens, id: \.stableID) { screen in
                    let active = store.settings.zones.layout(forScreenID: screen.stableID, ultrawide: screen.isUltrawide).id == layoutID
                    Button {
                        store.settings.zones.screenLayouts[screen.stableID] = layoutID
                    } label: {
                        Label(screen.localizedName, systemImage: active ? "checkmark.circle.fill" : "display")
                            .lineLimit(1)
                    }
                    .buttonStyle(GlassButtonStyle(prominent: active))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(padding: 14)
    }

    // MARK: Zone actions

    private func addZone() {
        let zone = Zone(x: 0.35, y: 0.2, w: 0.3, h: 0.6)
        layout.zones.append(zone)
        layout.kind = .canvas
        selectedZoneID = zone.id
    }

    private func split(sideBySide: Bool) {
        guard let index = selectedIndex else { return }
        let original = layout.zones[index]
        var first = original
        var second = original
        second.id = UUID()
        if sideBySide {
            first.w = original.w / 2
            second.w = original.w / 2
            second.x = original.x + original.w / 2
        } else {
            first.h = original.h / 2
            second.h = original.h / 2
            second.y = original.y + original.h / 2
        }
        layout.zones[index] = first
        layout.zones.insert(second, at: index + 1)
        layout.kind = .canvas
    }

    private func deleteZone() {
        guard let index = selectedIndex else { return }
        selectedZoneID = nil
        layout.zones.remove(at: index)
        layout.kind = .canvas
    }

    private func renumber() {
        layout.zones.sort { a, b in
            if abs(a.x - b.x) > 0.001 { return a.x < b.x }
            return a.y < b.y
        }
    }
}
