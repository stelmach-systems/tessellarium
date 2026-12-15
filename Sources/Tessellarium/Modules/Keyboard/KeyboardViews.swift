import AppKit
import SwiftUI
import UniformTypeIdentifiers

// MARK: - Menu bar

/// Quick on/off for each rule set, right in the menu bar popover.
struct KeyboardMenuSection: View {
    @ObservedObject var store: SettingsStore
    @ObservedObject var module: KeyboardModule

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if store.settings.keyboard.groups.isEmpty {
                Button {
                    AppActions.openSettings()
                } label: {
                    Label(L("Wybierz szablon, np. Windows → Mac", "Pick a template, e.g. Windows → Mac"), systemImage: "plus.circle.fill")
                }
                .buttonStyle(GlassButtonStyle())
            } else {
                if module.tapFailed {
                    Label(L("macOS nie pozwala jeszcze czytać klawiatury. Otwórz ustawienia modułu.",
                            "macOS doesn't let the app read the keyboard yet. Open the module settings."),
                          systemImage: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(Color.orange)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach($store.settings.keyboard.groups) { $group in
                    HStack(spacing: 8) {
                        Image(systemName: groupSymbol(group))
                            .frame(width: 16)
                            .foregroundStyle(.secondary)
                        Text(group.name.text).lineLimit(1)
                        Spacer()
                        if let app = module.frontmostApp, group.enabled, !group.applies(to: app.bundleID) {
                            Text(L("nie w \(app.name)", "not in \(app.name)"))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        Toggle("", isOn: $group.enabled)
                            .toggleStyle(.switch)
                            .labelsHidden()
                            .controlSize(.mini)
                    }
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                }
            }
        }
    }
}

func groupSymbol(_ group: KeyRuleGroup) -> String {
    if group.templateID == KeyboardSettings.customTemplateID { return "person.crop.circle" }
    return group.templateID.flatMap { KeyTemplates.template(id: $0)?.symbol } ?? "keyboard"
}

// MARK: - Settings page

struct KeyboardSettingsView: View {
    @ObservedObject var store: SettingsStore
    @ObservedObject var module: KeyboardModule
    @ObservedObject private var permissions = Permissions.shared
    @State private var editor: RuleEditorTarget?
    @State private var expanded: Set<UUID> = []

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 14) {
                IconBadge(symbol: module.symbol, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Keyboard Manager").font(.system(size: 28, weight: .bold, design: .rounded))
                    Text(L("Zmieniaj działanie klawiszy i skrótów globalnie albo tylko w wybranych aplikacjach.",
                           "Change what keys and shortcuts do, everywhere or only in chosen apps."))
                        .foregroundStyle(.secondary)
                }
            }

            statusCard

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    SectionTitle(text: L("Twoje zestawy", "Your rule sets"))
                    Spacer()
                    Button {
                        editor = RuleEditorTarget(groupID: nil, rule: nil)
                    } label: {
                        Label(L("Własne przemapowanie", "Custom remap"), systemImage: "plus")
                    }
                    .buttonStyle(GlassButtonStyle(prominent: true))
                }
                if store.settings.keyboard.groups.isEmpty {
                    Text(L("Nie masz jeszcze żadnych reguł. Dodaj szablon poniżej albo własne przemapowanie.",
                           "No rules yet. Add a template below or a custom remap."))
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .glassCard()
                }
                ForEach(store.settings.keyboard.groups) { group in
                    GroupCard(store: store, module: module, groupID: group.id,
                              isExpanded: Binding(
                                get: { expanded.contains(group.id) },
                                set: { if $0 { expanded.insert(group.id) } else { expanded.remove(group.id) } }),
                              onEdit: { rule in editor = RuleEditorTarget(groupID: group.id, rule: rule) },
                              onAdd: { editor = RuleEditorTarget(groupID: group.id, rule: nil) })
                }
            }

            VStack(alignment: .leading, spacing: 12) {
                SectionTitle(text: L("Szablony", "Templates"))
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 12)], spacing: 12) {
                    ForEach(KeyTemplates.all) { template in
                        TemplateCard(template: template, added: module.hasTemplate(template.id)) {
                            module.addTemplate(template)
                            if let added = store.settings.keyboard.groups.first(where: { $0.templateID == template.id }) {
                                expanded.insert(added.id)
                            }
                        }
                    }
                }
            }

            limitsCard
        }
        .sheet(item: $editor) { target in
            RuleEditorView(module: module, target: target) { rule in
                module.save(rule: rule, in: target.groupID)
                editor = nil
            } onCancel: {
                editor = nil
            }
        }
    }

    @ViewBuilder
    private var statusCard: some View {
        if !permissions.isTrusted {
            PermissionCard()
        } else if module.tapFailed {
            VStack(alignment: .leading, spacing: 8) {
                Label(L("macOS nie pozwala jeszcze czytać klawiatury", "macOS doesn't let the app read the keyboard yet"),
                      systemImage: "exclamationmark.triangle.fill")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.orange)
                Text(L("Włącz Tessellarium w Ustawieniach systemowych → Prywatność i ochrona → Monitorowanie wprowadzania. Moduł sam spróbuje ponownie.",
                       "Turn on Tessellarium in System Settings → Privacy & Security → Input Monitoring. The module retries by itself."))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button(L("Otwórz Monitorowanie wprowadzania", "Open Input Monitoring")) { module.requestInputMonitoring() }
                    .buttonStyle(GlassButtonStyle(prominent: true))
            }
            .glassCard(padding: 12)
        } else if module.isActive {
            Label(L("Przemapowania działają", "Remapping is on"), systemImage: "checkmark.seal.fill")
                .foregroundStyle(Color.green)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .glassCard(padding: 12)
        }
    }

    private var limitsCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionTitle(text: L("Dobrze wiedzieć", "Good to know"))
            Group {
                Text(L("• W polach haseł macOS ukrywa klawiaturę przed innymi aplikacjami, więc tam przemapowania nie działają.",
                       "• In password fields macOS hides the keyboard from other apps, so remapping pauses there."))
                Text(L("• Klawisza Caps Lock, fn/🌐 ani Touch ID nie da się tu przemapować.",
                       "• Caps Lock, fn/🌐 and Touch ID can't be remapped here."))
                Text(KeyLabels.format(L("• ⌃← i ⌃→ normalnie przełączają biurka. Szablon zamienia je na skok o słowo.",
                       "• ⌃← and ⌃→ normally switch Spaces. The templates turn them into word jumps.")))
                Text(L("• Reguły pasują do klawiszy, które naciskasz fizycznie. Zestawy wyżej na liście mają pierwszeństwo.",
                       "• Rules match the keys you physically press. Sets higher in the list win."))
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
        }
        .glassCard()
    }
}

struct RuleEditorTarget: Identifiable {
    let id = UUID()
    let groupID: UUID?
    let rule: KeyRule?
}

// MARK: - Template card

private struct TemplateCard: View {
    let template: KeyTemplate
    let added: Bool
    let onAdd: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                IconBadge(symbol: template.symbol, size: 30)
                Text(template.name.text).font(.system(size: 14, weight: .semibold, design: .rounded))
                Spacer()
            }
            Text(template.summary.text)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            HStack {
                Text(L("\(template.rules.count) reguł", "\(template.rules.count) rules"))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Spacer()
                if added {
                    Label(L("Dodany", "Added"), systemImage: "checkmark")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Button(L("Dodaj", "Add"), action: onAdd)
                        .buttonStyle(GlassButtonStyle(prominent: true))
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 130, alignment: .topLeading)
        .glassCard(padding: 14)
    }
}

// MARK: - Group card

private struct GroupCard: View {
    @ObservedObject var store: SettingsStore
    let module: KeyboardModule
    let groupID: UUID
    @Binding var isExpanded: Bool
    let onEdit: (KeyRule) -> Void
    let onAdd: () -> Void

    private var index: Int? { store.settings.keyboard.groups.firstIndex { $0.id == groupID } }

    var body: some View {
        if let index {
            let group = store.settings.keyboard.groups[index]
            let groupBinding = $store.settings.keyboard.groups[index]
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    IconBadge(symbol: groupSymbol(group), size: 30)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(group.name.text).font(.system(size: 14, weight: .semibold, design: .rounded))
                        Text(L("\(group.rules.filter(\.enabled).count) z \(group.rules.count) reguł włączonych",
                               "\(group.rules.filter(\.enabled).count) of \(group.rules.count) rules on"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { isExpanded.toggle() }
                    } label: {
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    }
                    .buttonStyle(GlassButtonStyle())
                    .help(isExpanded ? L("Zwiń", "Collapse") : L("Pokaż reguły", "Show rules"))
                    Menu {
                        Button(L("Przenieś wyżej", "Move up")) { module.moveGroup(groupID, by: -1) }
                        Button(L("Przenieś niżej", "Move down")) { module.moveGroup(groupID, by: 1) }
                        Divider()
                        Button(L("Usuń zestaw", "Delete set"), role: .destructive) { module.deleteGroup(groupID) }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    Toggle("", isOn: groupBinding.enabled)
                        .toggleStyle(.switch)
                        .labelsHidden()
                }

                if let summary = group.summary {
                    Text(summary.text)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                AppListRow(title: L("Nie działa w:", "Off in:"), apps: groupBinding.excludedApps)
                if isExpanded || !group.onlyApps.isEmpty {
                    AppListRow(title: L("Tylko w:", "Only in:"), apps: groupBinding.onlyApps)
                }

                if isExpanded {
                    Divider().opacity(0.4)
                    ForEach(groupBinding.rules) { $rule in
                        RuleRow(rule: $rule,
                                onEdit: { onEdit(rule) },
                                onDelete: { module.deleteRule(rule.id, in: groupID) })
                    }
                    Button {
                        onAdd()
                    } label: {
                        Label(L("Dodaj regułę", "Add rule"), systemImage: "plus")
                    }
                    .buttonStyle(GlassButtonStyle())
                    .padding(.top, 4)
                }
            }
            .glassCard(padding: 14)
            .opacity(group.enabled ? 1 : 0.7)
        }
    }
}

private struct RuleRow: View {
    @Binding var rule: KeyRule
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Toggle("", isOn: $rule.enabled)
                .toggleStyle(.checkbox)
                .labelsHidden()
            KeyCap(keys: rule.fromDisplay)
            Image(systemName: isSwap ? "arrow.left.arrow.right" : "arrow.right")
                .font(.caption)
                .foregroundStyle(.secondary)
            KeyCap(keys: rule.toDisplay)
            if let title = rule.title?.text, !title.isEmpty {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            if isEditable {
                Button(action: onEdit) { Image(systemName: "pencil") }
                    .buttonStyle(.borderless)
                    .help(L("Edytuj", "Edit"))
            }
            Button(action: onDelete) { Image(systemName: "trash") }
                .buttonStyle(.borderless)
                .help(L("Usuń", "Delete"))
        }
        .opacity(rule.enabled ? 1 : 0.5)
    }

    private var isEditable: Bool {
        if case .shortcutModifier = rule.kind { return false }
        return true
    }

    private var isSwap: Bool {
        if case .swap = rule.kind { return true }
        return false
    }
}

/// Chips of apps with a remove button, plus a menu to add a running app or one from disk.
private struct AppListRow: View {
    let title: String
    @Binding var apps: [AppRef]

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 80, alignment: .leading)
            WrapStack(spacing: 6) {
                ForEach(apps) { app in
                    HStack(spacing: 4) {
                        Text(app.name)
                        Button {
                            apps.removeAll { $0.bundleID == app.bundleID }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                        }
                        .buttonStyle(.borderless)
                    }
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(.ultraThinMaterial, in: Capsule())
                }
                Menu {
                    ForEach(runningApps) { app in
                        Button(app.name) { add(app) }
                    }
                    Divider()
                    Button(L("Wybierz z dysku…", "Choose from disk…")) { chooseFromDisk() }
                } label: {
                    Image(systemName: "plus.circle")
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
            }
        }
    }

    private var runningApps: [AppRef] {
        let own = Bundle.main.bundleIdentifier
        var seen = Set<String>()
        return NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy == .regular }
            .compactMap { app -> AppRef? in
                guard let id = app.bundleIdentifier, id != own, seen.insert(id).inserted else { return nil }
                return AppRef(bundleID: id, name: app.localizedName ?? id)
            }
            .filter { app in !apps.contains(where: { $0.bundleID == app.bundleID }) }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    private func add(_ app: AppRef) {
        guard !apps.contains(where: { $0.bundleID == app.bundleID }) else { return }
        apps.append(app)
    }

    private func chooseFromDisk() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.application]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowsMultipleSelection = true
        guard panel.runModal() == .OK else { return }
        for url in panel.urls {
            guard let bundle = Bundle(url: url), let id = bundle.bundleIdentifier else { continue }
            let name = FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: "")
            add(AppRef(bundleID: id, name: name))
        }
    }
}

/// Lays children out left to right and wraps to new lines.
struct WrapStack: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, maxX: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0 && x + size.width > width {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            maxX = max(maxX, x - spacing)
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: min(maxX, width), height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > bounds.minX && x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

// MARK: - Rule editor

private enum RuleKindChoice: String, CaseIterable, Identifiable {
    case remap, tap, swap
    var id: String { rawValue }
    var title: String {
        switch self {
        case .remap: return L("Klawisz lub skrót", "Key or shortcut")
        case .tap: return L("Sam modyfikator", "Modifier alone")
        case .swap: return L("Zamiana modyfikatorów", "Swap modifiers")
        }
    }
}

struct RuleEditorView: View {
    let module: KeyboardModule
    let target: RuleEditorTarget
    let onSave: (KeyRule) -> Void
    let onCancel: () -> Void

    @State private var choice: RuleKindChoice = .remap
    @State private var from: KeyCombo?
    @State private var to: KeyCombo?
    @State private var disableKey = false
    @State private var tapKey: RemapModifierKey = .command
    @State private var swapA: RemapModifierKey = .control
    @State private var swapB: RemapModifierKey = .command
    @State private var side: ModifierSide = .both
    @State private var hold = false
    @State private var title = ""
    @State private var recording: Recording?

    private enum Recording { case from, to }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(target.rule == nil ? L("Nowe przemapowanie", "New remap") : L("Edytuj regułę", "Edit rule"))
                .font(.system(size: 20, weight: .bold, design: .rounded))

            Picker("", selection: $choice) {
                ForEach(RuleKindChoice.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            switch choice {
            case .remap: remapFields
            case .tap: tapFields
            case .swap: swapFields
            }

            HStack {
                Text(L("Opis (opcjonalnie)", "Description (optional)")).font(.caption).foregroundStyle(.secondary)
                TextField("", text: $title)
                    .textFieldStyle(.roundedBorder)
            }

            HStack {
                Spacer()
                Button(L("Anuluj", "Cancel")) {
                    module.cancelRecording()
                    onCancel()
                }
                .buttonStyle(GlassButtonStyle())
                .keyboardShortcut(.cancelAction)
                Button(L("Zapisz", "Save")) {
                    module.cancelRecording()
                    if let rule = makeRule() { onSave(rule) }
                }
                .buttonStyle(GlassButtonStyle(prominent: true))
                .disabled(makeRule() == nil)
            }
        }
        .padding(24)
        .frame(width: 540)
        .background(.regularMaterial)
        .onAppear(perform: load)
        .onDisappear { module.cancelRecording() }
    }

    private var remapFields: some View {
        VStack(alignment: .leading, spacing: 12) {
            comboRow(title: L("Gdy naciśniesz", "When you press"), combo: from, which: .from)
            Toggle(L("Wyłącz ten klawisz", "Turn this key off"), isOn: $disableKey)
            if !disableKey {
                HStack(spacing: 10) {
                    comboRow(title: L("Wyślij", "Send"), combo: to, which: .to)
                    Menu(L("Gotowe akcje", "Presets")) {
                        ForEach(KeyTemplates.commonActions) { action in
                            Button("\(action.title)   \(KeyLabels.format(action.combo.display))") {
                                recording = nil
                                module.cancelRecording()
                                to = action.combo
                            }
                        }
                    }
                    .fixedSize()
                }
                Toggle(L("Trzymaj modyfikatory, dopóki puszczasz klawisze (jak Alt+Tab)",
                         "Keep modifiers held until you let go (like Alt+Tab)"), isOn: $hold)
                    .font(.caption)
            }
        }
    }

    private var tapFields: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker(L("Gdy sam naciśniesz i puścisz", "When you press and release alone"), selection: $tapKey) {
                ForEach(RemapModifierKey.allCases) { Text($0.title).tag($0) }
            }
            HStack(spacing: 10) {
                comboRow(title: L("Wyślij", "Send"), combo: to, which: .to)
                Menu(L("Gotowe akcje", "Presets")) {
                    ForEach(KeyTemplates.commonActions) { action in
                        Button("\(action.title)   \(KeyLabels.format(action.combo.display))") { to = action.combo }
                    }
                }
                .fixedSize()
            }
            Text(L("Działa, gdy modyfikator zostanie puszczony w ciągu pół sekundy i bez innego klawisza czy kliknięcia.",
                   "Fires when the modifier is released within half a second with no other key or click."))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var swapFields: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Picker("", selection: $swapA) {
                    ForEach(RemapModifierKey.allCases) { Text($0.title).tag($0) }
                }
                .labelsHidden()
                Image(systemName: "arrow.left.arrow.right")
                Picker("", selection: $swapB) {
                    ForEach(RemapModifierKey.allCases) { Text($0.title).tag($0) }
                }
                .labelsHidden()
            }
            Picker(L("Strona klawiatury", "Keyboard side"), selection: $side) {
                ForEach(ModifierSide.allCases) { Text($0.title).tag($0) }
            }
            Text(KeyLabels.format(L("Wskazówka: zamiana tylko lewych ⌥ i ⌘ zostawia prawy Alt do polskich liter.",
                   "Tip: swapping only the left ⌥ and ⌘ keeps right Alt free for accented letters.")))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func comboRow(title: String, combo: KeyCombo?, which: Recording) -> some View {
        HStack(spacing: 10) {
            Text(title)
                .frame(width: 120, alignment: .leading)
            Button {
                if recording == which {
                    recording = nil
                    module.cancelRecording()
                } else {
                    recording = which
                    module.record { combo in
                        if which == .from { from = combo } else { to = combo }
                        recording = nil
                    }
                }
            } label: {
                Text(recording == which ? L("Naciśnij klawisze…", "Press keys…") : (combo.map { KeyLabels.format($0.display) } ?? L("Nagraj", "Record")))
                    .frame(minWidth: 140)
            }
            .buttonStyle(GlassButtonStyle(prominent: recording == which))
        }
    }

    private func load() {
        guard let rule = target.rule else { return }
        hold = rule.holdModifiers
        title = rule.title?.text ?? ""
        switch rule.kind {
        case let .remap(f, t):
            choice = .remap
            from = f
            to = t
            disableKey = t == nil
        case let .modifierTap(key, t):
            choice = .tap
            tapKey = key
            to = t
        case let .swap(a, b, s):
            choice = .swap
            swapA = a
            swapB = b
            side = s
        case .shortcutModifier:
            break // made by templates only; can be switched off or deleted, not edited
        }
    }

    private func makeRule() -> KeyRule? {
        let kind: KeyRuleKind
        switch choice {
        case .remap:
            guard let from else { return nil }
            if disableKey {
                kind = .remap(from: from, to: nil)
            } else {
                guard let to, to != from else { return nil }
                kind = .remap(from: from, to: to)
            }
        case .tap:
            guard let to else { return nil }
            kind = .modifierTap(tapKey, to: to)
        case .swap:
            guard swapA != swapB else { return nil }
            kind = .swap(swapA, swapB, side: side)
        }
        var rule = target.rule ?? KeyRule(kind)
        rule.kind = kind
        rule.holdModifiers = choice == .remap && !disableKey && hold
        let trimmed = title.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty {
            rule.title = nil
        } else if trimmed != rule.title?.text {
            rule.title = LocalizedText(trimmed)
        }
        return rule
    }
}
