import Foundation

/// Settings shared by the whole app. Each module keeps its own section.
struct AppSettings: Codable {
    var enabledModules: [String: Bool] = [:]
    var language: AppLanguage = .system
    var keyLabels: KeyLabelStyle = .mac
    var updates = UpdateSettings()
    var zones = ZonesSettings()
    var keyboard = KeyboardSettings()
    var mouse = MouseSettings()
    var onTop = OnTopSettings()
    var rename = RenameSettings()
    var workspaces = WorkspacesSettings()

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        enabledModules = try c.decodeIfPresent([String: Bool].self, forKey: .enabledModules) ?? [:]
        language = (try? c.decodeIfPresent(AppLanguage.self, forKey: .language)) ?? .system
        keyLabels = (try? c.decodeIfPresent(KeyLabelStyle.self, forKey: .keyLabels)) ?? .mac
        updates = (try? c.decodeIfPresent(UpdateSettings.self, forKey: .updates)) ?? UpdateSettings()
        zones = (try? c.decodeIfPresent(ZonesSettings.self, forKey: .zones)) ?? ZonesSettings()
        keyboard = (try? c.decodeIfPresent(KeyboardSettings.self, forKey: .keyboard)) ?? KeyboardSettings()
        mouse = (try? c.decodeIfPresent(MouseSettings.self, forKey: .mouse)) ?? MouseSettings()
        onTop = (try? c.decodeIfPresent(OnTopSettings.self, forKey: .onTop)) ?? OnTopSettings()
        rename = (try? c.decodeIfPresent(RenameSettings.self, forKey: .rename)) ?? RenameSettings()
        workspaces = (try? c.decodeIfPresent(WorkspacesSettings.self, forKey: .workspaces)) ?? WorkspacesSettings()
    }
}

@MainActor
final class SettingsStore: ObservableObject {
    static let shared = SettingsStore()

    @Published var settings: AppSettings {
        didSet {
            Localization.language = settings.language
            KeyLabels.style = settings.keyLabels
            scheduleSave()
        }
    }

    let fileURL: URL
    private var saveTask: Task<Void, Never>?

    convenience init() {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/Application Support")
        let dir = base.appendingPathComponent("Tessellarium", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        self.init(fileURL: dir.appendingPathComponent("settings.json"))
    }

    /// A store backed by any file (tests use a temporary one).
    init(fileURL: URL) {
        self.fileURL = fileURL

        if let data = try? Data(contentsOf: fileURL),
           let decoded = try? JSONDecoder().decode(AppSettings.self, from: data) {
            settings = decoded
        } else {
            settings = AppSettings()
        }
        Localization.language = settings.language
        KeyLabels.style = settings.keyLabels
    }

    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 400_000_000)
            guard !Task.isCancelled else { return }
            self?.saveNow()
        }
    }

    func saveNow() {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(settings) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
