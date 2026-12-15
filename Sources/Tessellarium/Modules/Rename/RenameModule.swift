import AppKit
import Carbon
import SwiftUI
import UniformTypeIdentifiers

/// PowerRename-style bulk renaming with a live preview, regular expressions and numbering.
@MainActor
final class RenameModule: TessellariumModule {
    let id = "rename"
    let name = "PowerRename"
    let symbol = "character.cursor.ibeam"
    var summary: String { KeyLabels.format(L("Zmień nazwy wielu plików naraz: ⌃⌥R w Finderze", "Rename many files at once: ⌃⌥R in Finder")) }
    let enabledByDefault = true

    private let store: SettingsStore
    private let services = RenameServiceProvider()
    private var session: RenameSession?
    private(set) var isRunning = false

    init(store: SettingsStore) {
        self.store = store
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        services.onFiles = { [weak self] urls in self?.open(with: urls) }
        NSApp.servicesProvider = services
        NSUpdateDynamicServices()
        registerHotkeys()
    }

    func stop() {
        isRunning = false
        HotKeyCenter.shared.unregister(owner: id)
        if (NSApp.servicesProvider as AnyObject?) === services { NSApp.servicesProvider = nil }
    }

    func registerHotkeys() {
        let center = HotKeyCenter.shared
        center.unregister(owner: id)
        guard isRunning, store.settings.rename.hotkeysEnabled else { return }
        center.register(owner: id, keyCode: kVK_ANSI_R, modifiers: controlKey | optionKey) { [weak self] in
            self?.openWithFinderSelection()
        }
    }

    func makeSettingsView() -> AnyView {
        AnyView(RenameSettingsView(store: store, module: self))
    }

    func makeMenuSection() -> AnyView? {
        AnyView(
            Button {
                AppActions.closePopover()
                self.open(with: [])
            } label: {
                Label(L("Zmień nazwy plików…", "Rename files…"), systemImage: "character.cursor.ibeam")
            }
            .buttonStyle(GlassButtonStyle())
        )
    }

    // MARK: Window

    func openWithFinderSelection() {
        let selection = NSWorkspace.shared.frontmostApplication?.bundleIdentifier == "com.apple.finder"
            ? RenameSession.finderSelection() : []
        open(with: selection)
    }

    func open(with urls: [URL]) {
        let session = self.session ?? RenameSession(options: store.settings.rename.options)
        session.onOptionsChange = { [weak self] options in self?.store.settings.rename.options = options }
        self.session = session
        if !urls.isEmpty { session.add(urls) }
        WindowRouter.shared.open(id: "rename", title: L("Tessellarium – zmiana nazw", "Tessellarium – rename"),
                                 size: CGSize(width: 980, height: 680)) {
            RenameView(session: session)
        }
    }
}

/// Finder → right-click → Services (Quick Actions) → "Rename with Tessellarium".
final class RenameServiceProvider: NSObject {
    var onFiles: (([URL]) -> Void)?

    @objc func renameFiles(_ pasteboard: NSPasteboard, userData: String?, error: AutoreleasingUnsafeMutablePointer<NSString?>) {
        let urls = pasteboard.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL] ?? []
        MainActor.assumeIsolated { onFiles?(urls) }
    }
}

// MARK: - Rename window

struct RenameView: View {
    @ObservedObject var session: RenameSession
    @State private var dropTargeted = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                IconBadge(symbol: "character.cursor.ibeam", size: 34)
                Text("PowerRename").font(.system(size: 24, weight: .bold, design: .rounded))
                Spacer()
                Button {
                    chooseFiles()
                } label: {
                    Label(L("Dodaj pliki…", "Add files…"), systemImage: "plus")
                }
                .buttonStyle(GlassButtonStyle())
                Button(L("Wyczyść", "Clear")) { session.clear() }
                    .buttonStyle(GlassButtonStyle())
                    .disabled(session.urls.isEmpty)
            }
            .padding(.top, 18)

            optionsCard

            previewTable
                .frame(maxHeight: .infinity)

            HStack(spacing: 10) {
                Text(summaryText)
                    .font(.callout)
                    .foregroundStyle(session.problemCount > 0 ? Color.orange : Color.secondary)
                if let message = session.message {
                    Text(message).font(.callout).foregroundStyle(.secondary).lineLimit(2)
                }
                Spacer()
                Button(L("Cofnij", "Undo")) { session.undo() }
                    .buttonStyle(GlassButtonStyle())
                    .disabled(session.lastBatch.isEmpty)
                Button(L("Zmień nazwy", "Rename")) { session.apply() }
                    .buttonStyle(GlassButtonStyle(prominent: true))
                    .disabled(session.renameCount == 0 || session.regexError != nil)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(22)
        .frame(minWidth: 820, minHeight: 560)
        .background(AuroraBackground())
        .onDrop(of: [.fileURL], isTargeted: $dropTargeted) { providers in
            for provider in providers {
                _ = provider.loadObject(ofClass: URL.self) { url, _ in
                    guard let url else { return }
                    Task { @MainActor in session.add([url]) }
                }
            }
            return true
        }
    }

    private var summaryText: String {
        if session.urls.isEmpty {
            return L("Przeciągnij tu pliki z Findera albo kliknij „Dodaj pliki…”.", "Drag files here from Finder or click “Add files…”.")
        }
        var text = L("Zmieni się: \(session.renameCount) z \(session.urls.count)", "\(session.renameCount) of \(session.urls.count) will change")
        if session.problemCount > 0 {
            text += L(" · konflikty: \(session.problemCount) (pominięte)", " · \(session.problemCount) conflicts (skipped)")
        }
        return text
    }

    private var optionsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                TextField(L("Szukaj", "Search for"), text: $session.options.search)
                    .textFieldStyle(.roundedBorder)
                Image(systemName: "arrow.right").foregroundStyle(.secondary)
                TextField(L("Zamień na (np. Zdjęcie {n})", "Replace with (e.g. Photo {n})"), text: $session.options.replace)
                    .textFieldStyle(.roundedBorder)
            }
            if let error = session.regexError {
                Text(error).font(.caption).foregroundStyle(Color.orange)
            }
            HStack(spacing: 16) {
                Toggle(L("Wyrażenia regularne", "Regular expressions"), isOn: $session.options.useRegex)
                Toggle(L("Wielkość liter", "Match case"), isOn: $session.options.caseSensitive)
                Toggle(L("Wszystkie wystąpienia", "All occurrences"), isOn: $session.options.replaceAll)
                Toggle(L("Pliki", "Files"), isOn: $session.options.includeFiles)
                Toggle(L("Foldery", "Folders"), isOn: $session.options.includeFolders)
            }
            .toggleStyle(.checkbox)
            .font(.callout)
            HStack(spacing: 16) {
                Picker(L("Zmieniaj", "Apply to"), selection: $session.options.scope) {
                    ForEach(RenameScope.allCases) { Text($0.title).tag($0) }
                }
                .frame(width: 260)
                Picker(L("Litery", "Case"), selection: $session.options.textCase) {
                    ForEach(TextCase.allCases) { Text($0.title).tag($0) }
                }
                .frame(width: 240)
                Spacer()
            }
            HStack(spacing: 12) {
                Text(L("Numer {n}:", "Number {n}:")).font(.callout)
                Stepper(L("od \(session.options.counterStart)", "from \(session.options.counterStart)"),
                        value: $session.options.counterStart, in: 0...100_000)
                Stepper(L("co \(session.options.counterStep)", "step \(session.options.counterStep)"),
                        value: $session.options.counterStep, in: 1...1000)
                Stepper(L("cyfr: \(session.options.counterPadding)", "digits: \(session.options.counterPadding)"),
                        value: $session.options.counterPadding, in: 1...8)
                Spacer()
            }
            .font(.callout)
            Text(L("Wskazówka: {n} wstawia kolejny numer, a przy wyrażeniach regularnych $1, $2 wstawiają znalezione grupy.",
                   "Tip: {n} inserts a running number; with regular expressions $1, $2 insert the captured groups."))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .glassCard(padding: 14)
    }

    private var previewTable: some View {
        VStack(spacing: 0) {
            HStack {
                Text(L("Obecna nazwa", "Current name")).frame(maxWidth: .infinity, alignment: .leading)
                Text(L("Nowa nazwa", "New name")).frame(maxWidth: .infinity, alignment: .leading)
                Spacer().frame(width: 44)
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            Divider().opacity(0.4)
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(session.previews.indices, id: \.self) { index in
                        let preview = session.previews[index]
                        HStack(spacing: 8) {
                            Text(preview.original)
                                .lineLimit(1)
                                .truncationMode(.middle)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text(preview.newName)
                                .lineLimit(1)
                                .truncationMode(.middle)
                                .foregroundStyle(color(for: preview.status))
                                .fontWeight(preview.willRename ? .semibold : .regular)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .help(help(for: preview.status))
                            statusIcon(preview.status)
                                .frame(width: 18)
                            Button {
                                session.remove(at: index)
                            } label: {
                                Image(systemName: "minus.circle")
                            }
                            .buttonStyle(.borderless)
                            .help(L("Usuń z listy", "Remove from list"))
                        }
                        .font(.system(size: 12.5))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(index.isMultiple(of: 2) ? Color.primary.opacity(0.03) : Color.clear)
                    }
                }
            }
        }
        .glassCard(padding: 0)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                .strokeBorder(Theme.accent, lineWidth: dropTargeted ? 2 : 0)
        )
    }

    private func color(for status: RenamePreview.Status) -> Color {
        switch status {
        case .renamed: return .primary
        case .duplicate, .invalid: return .orange
        case .unchanged, .skipped: return .secondary
        }
    }

    private func help(for status: RenamePreview.Status) -> String {
        switch status {
        case .renamed: return L("Zostanie zmieniona", "Will be renamed")
        case .unchanged: return L("Bez zmian", "No change")
        case .skipped: return L("Pominięty (filtr plików/folderów)", "Skipped (file/folder filter)")
        case .duplicate: return L("Taka nazwa już jest w tym folderze – pominięty", "That name already exists in this folder – skipped")
        case .invalid(let reason): return L("Nieprawidłowa nazwa: \(reason)", "Invalid name: \(reason)")
        }
    }

    @ViewBuilder
    private func statusIcon(_ status: RenamePreview.Status) -> some View {
        switch status {
        case .renamed: Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.green)
        case .duplicate, .invalid: Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(Color.orange)
        case .unchanged, .skipped: Image(systemName: "circle").foregroundStyle(.tertiary)
        }
    }

    private func chooseFiles() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = true
        panel.canChooseFiles = true
        guard panel.runModal() == .OK else { return }
        session.add(panel.urls)
    }
}

// MARK: - Settings page

struct RenameSettingsView: View {
    @ObservedObject var store: SettingsStore
    let module: RenameModule

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 14) {
                IconBadge(symbol: module.symbol, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("PowerRename").font(.system(size: 28, weight: .bold, design: .rounded))
                    Text(L("Zmieniaj nazwy wielu plików naraz, z podglądem przed zmianą.",
                           "Rename many files at once, with a preview before anything changes."))
                        .foregroundStyle(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                SectionTitle(text: L("Jak otworzyć", "How to open"))
                Group {
                    Text(KeyLabels.format(L("• Zaznacz pliki w Finderze i naciśnij ⌃⌥R. Za pierwszym razem macOS zapyta, czy Tessellarium może sterować Finderem.",
                                            "• Select files in Finder and press ⌃⌥R. The first time, macOS asks whether Tessellarium may control Finder.")))
                    Text(L("• W Finderze: prawy przycisk → Usługi (albo Szybkie czynności) → „Rename with Tessellarium”.",
                           "• In Finder: right-click → Services (or Quick Actions) → “Rename with Tessellarium”."))
                    Text(L("• Z menu Tessellarium → „Zmień nazwy plików…”, potem przeciągnij pliki do okna.",
                           "• From the Tessellarium menu → “Rename files…”, then drag files into the window."))
                }
                .font(.callout)
                .fixedSize(horizontal: false, vertical: true)
                Button(L("Otwórz okno zmiany nazw", "Open the rename window")) { module.open(with: []) }
                    .buttonStyle(GlassButtonStyle(prominent: true))
                    .padding(.top, 4)
            }
            .glassCard()

            VStack(alignment: .leading, spacing: 6) {
                SectionTitle(text: L("Co potrafi", "What it does"))
                Group {
                    Text(L("• Szukaj i zamień, także wyrażeniami regularnymi z grupami ($1, $2).", "• Search and replace, also with regular expressions and groups ($1, $2)."))
                    Text(L("• Numerowanie {n} z wyborem początku, kroku i liczby cyfr (001, 002…).", "• Numbering with {n}: choose the start, step and digits (001, 002…)."))
                    Text(L("• Zmiana wielkości liter, tylko nazwy, tylko rozszerzenia albo obu.", "• Change letter case; name only, extension only or both."))
                    Text(L("• Podgląd na żywo; konflikty nazw są oznaczane i pomijane, nic nie zostaje nadpisane.", "• Live preview; name clashes are flagged and skipped, nothing is ever overwritten."))
                    Text(L("• Przycisk „Cofnij” przywraca ostatnią zmianę.", "• The Undo button restores the last rename."))
                }
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            }
            .glassCard()

            VStack(alignment: .leading, spacing: 6) {
                SettingRow(title: L("Skrót klawiszowy", "Keyboard shortcut"),
                           subtitle: KeyLabels.format(L("⌃⌥R otwiera okno z plikami zaznaczonymi w Finderze", "⌃⌥R opens the window with the files selected in Finder"))) {
                    Toggle("", isOn: $store.settings.rename.hotkeysEnabled)
                        .toggleStyle(.switch)
                        .labelsHidden()
                        .onChange(of: store.settings.rename.hotkeysEnabled) { _, _ in
                            module.registerHotkeys()
                        }
                }
            }
            .glassCard()
        }
    }
}
