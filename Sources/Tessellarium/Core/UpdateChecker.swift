import AppKit
import Foundation
@preconcurrency import UserNotifications

/// Update preferences, stored with the rest of the settings.
struct UpdateSettings: Codable, Equatable {
    /// Check GitHub Releases automatically (about once a day).
    var automaticChecks = true
    /// Also show a macOS notification when a new version is found.
    var notify = true
    /// A version the user chose to skip. Newer versions are still announced.
    var skippedVersion: String?
    /// The newest version a notification was already shown for (one notification per version).
    var notifiedVersion: String?
    var lastCheck: Date?

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        automaticChecks = (try? c.decodeIfPresent(Bool.self, forKey: .automaticChecks)) ?? true
        notify = (try? c.decodeIfPresent(Bool.self, forKey: .notify)) ?? true
        skippedVersion = try? c.decodeIfPresent(String.self, forKey: .skippedVersion)
        notifiedVersion = try? c.decodeIfPresent(String.self, forKey: .notifiedVersion)
        lastCheck = try? c.decodeIfPresent(Date.self, forKey: .lastCheck)
    }
}

/// A version number such as `1.4.2`, `v2.0` or `1.0.0-beta.2`.
/// A pre-release sorts before the release it leads up to (`1.0.0-beta < 1.0.0`).
struct SemanticVersion: Comparable, CustomStringConvertible {
    let numbers: [Int]
    let preRelease: String?

    init?(_ string: String) {
        var s = string.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.first == "v" || s.first == "V" { s.removeFirst() }
        s = String(s.split(separator: "+", maxSplits: 1).first ?? "")   // drop build metadata
        let parts = s.split(separator: "-", maxSplits: 1)
        guard let core = parts.first, !core.isEmpty else { return nil }
        var numbers: [Int] = []
        for piece in core.split(separator: ".", omittingEmptySubsequences: false) {
            guard let n = Int(piece), n >= 0 else { return nil }
            numbers.append(n)
        }
        guard !numbers.isEmpty, numbers.count <= 4 else { return nil }
        while numbers.count < 3 { numbers.append(0) }
        self.numbers = numbers
        self.preRelease = parts.count > 1 ? String(parts[1]) : nil
    }

    var description: String {
        numbers.map(String.init).joined(separator: ".") + (preRelease.map { "-\($0)" } ?? "")
    }

    static func == (a: SemanticVersion, b: SemanticVersion) -> Bool {
        a.padded(to: b) == b.padded(to: a) && a.preRelease == b.preRelease
    }

    static func < (a: SemanticVersion, b: SemanticVersion) -> Bool {
        let x = a.padded(to: b), y = b.padded(to: a)
        if x != y { return x.lexicographicallyPrecedes(y) }
        switch (a.preRelease, b.preRelease) {
        case (nil, nil), (nil, _?): return false
        case (_?, nil): return true
        case let (p?, q?): return p.compare(q, options: .numeric) == .orderedAscending
        }
    }

    private func padded(to other: SemanticVersion) -> [Int] {
        numbers + Array(repeating: 0, count: max(0, other.numbers.count - numbers.count))
    }
}

/// What the GitHub Releases API returns (only the fields we use).
struct GitHubRelease: Decodable, Equatable {
    let tagName: String
    let name: String?
    let htmlURL: URL
    let body: String?
    let draft: Bool
    let prerelease: Bool

    enum CodingKeys: String, CodingKey {
        case tagName = "tag_name", name, htmlURL = "html_url", body, draft, prerelease
    }
}

struct AvailableUpdate: Equatable {
    let version: String
    let pageURL: URL
    let notes: String
}

/// Looks for new versions on GitHub Releases and tells the user about them.
///
/// Privacy: one anonymous HTTPS GET to api.github.com about once a day (ephemeral session,
/// no cookies, no identifiers besides the app version in the User-Agent). Nothing is downloaded
/// or installed automatically: the user gets a banner, a dot on the menu bar icon and,
/// if allowed, one macOS notification per version, and decides what to do.
@MainActor
final class UpdateChecker: ObservableObject {
    static let shared = UpdateChecker(store: .shared)

    enum State: Equatable {
        case idle, checking, upToDate, noReleases, failed(String)
    }

    @Published private(set) var available: AvailableUpdate?
    @Published private(set) var state: State = .idle

    /// Called when `available` changes, e.g. to put a dot on the menu bar icon.
    var onAvailabilityChange: ((AvailableUpdate?) -> Void)?

    static let checkInterval: TimeInterval = 24 * 60 * 60

    /// The running version (injectable for tests).
    let installedVersion: String

    private let store: SettingsStore
    private let fetch: (URLRequest) async throws -> (Data, URLResponse)
    private var scheduler: NSBackgroundActivityScheduler?
    private var notificationDelegate: UpdateNotificationDelegate?

    init(store: SettingsStore,
         installedVersion: String = UpdateChecker.currentVersion,
         fetch: ((URLRequest) async throws -> (Data, URLResponse))? = nil) {
        self.store = store
        self.installedVersion = installedVersion
        if let fetch {
            self.fetch = fetch
        } else {
            let config = URLSessionConfiguration.ephemeral
            config.timeoutIntervalForRequest = 15
            config.httpCookieStorage = nil
            config.urlCache = nil
            let session = URLSession(configuration: config)
            self.fetch = { try await session.data(for: $0) }
        }
    }

    // MARK: Versions and settings

    nonisolated static var currentVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.0.0"
    }

    /// `owner/repo` from Info.plist (`TSUpdateRepository`), so a fork can point at its own releases.
    nonisolated static var repository: String {
        (Bundle.main.object(forInfoDictionaryKey: "TSUpdateRepository") as? String)
            ?? "stelmach-systems/tessellarium"
    }

    nonisolated static var releasesPage: URL {
        URL(string: "https://github.com/\(repository)/releases")!
    }

    var settings: UpdateSettings {
        get { store.settings.updates }
        set { store.settings.updates = newValue }
    }

    // MARK: Scheduling

    /// Starts daily background checks. Uses the system scheduler, so it costs no
    /// wakeups of its own: macOS runs the check when the Mac is awake and idle enough.
    func start() {
        guard scheduler == nil else { return }
        let activity = NSBackgroundActivityScheduler(identifier: "io.github.stelmach-systems.Tessellarium.update-check")
        activity.repeats = true
        activity.interval = Self.checkInterval
        activity.tolerance = 60 * 60
        activity.qualityOfService = .utility
        activity.schedule { [weak self] completion in
            Task { @MainActor in
                await self?.checkIfDue()
                completion(.finished)
            }
        }
        scheduler = activity

        // First check shortly after launch, if the last one is older than a day.
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 8_000_000_000)
            await self?.checkIfDue()
        }
    }

    func stop() {
        scheduler?.invalidate()
        scheduler = nil
    }

    func checkIfDue(now: Date = Date()) async {
        guard settings.automaticChecks else { return }
        if let last = settings.lastCheck, now.timeIntervalSince(last) < Self.checkInterval - 60 * 60 {
            return
        }
        await check(userInitiated: false)
    }

    // MARK: Checking

    func check(userInitiated: Bool) async {
        guard state != .checking else { return }
        state = .checking

        var request = URLRequest(url: URL(string: "https://api.github.com/repos/\(Self.repository)/releases/latest")!)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("2022-11-28", forHTTPHeaderField: "X-GitHub-Api-Version")
        request.setValue("Tessellarium/\(installedVersion)", forHTTPHeaderField: "User-Agent")

        do {
            let (data, response) = try await fetch(request)
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            settings.lastCheck = Date()
            switch status {
            case 200:
                let release = try JSONDecoder().decode(GitHubRelease.self, from: data)
                apply(release, userInitiated: userInitiated)
            case 404:
                // No published release yet (or the repository is still private).
                setAvailable(nil)
                state = .noReleases
            default:
                state = .failed(L("GitHub odpowiedział kodem \(status).", "GitHub answered with status \(status)."))
            }
        } catch {
            state = .failed(L("Brak połączenia z GitHubem.", "Could not reach GitHub."))
        }
    }

    /// Decides whether a release is worth announcing. Internal for tests.
    func apply(_ release: GitHubRelease, userInitiated: Bool) {
        guard !release.draft, !release.prerelease,
              let latest = SemanticVersion(release.tagName),
              let current = SemanticVersion(installedVersion),
              current < latest else {
            setAvailable(nil)
            state = .upToDate
            return
        }
        let version = latest.description
        state = .upToDate
        // A skipped version stays hidden in the background, but a manual check still shows it.
        if !userInitiated, settings.skippedVersion == version {
            setAvailable(nil)
            return
        }
        let notes = (release.body ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        setAvailable(AvailableUpdate(version: version, pageURL: release.htmlURL, notes: notes))
        if settings.notify, settings.notifiedVersion != version {
            settings.notifiedVersion = version
            postNotification(version: version, url: release.htmlURL)
        }
    }

    private func setAvailable(_ update: AvailableUpdate?) {
        guard available != update else { return }
        available = update
        onAvailabilityChange?(update)
    }

    // MARK: User actions

    func openReleasePage() {
        NSWorkspace.shared.open(available?.pageURL ?? Self.releasesPage)
    }

    func skipAvailableVersion() {
        guard let version = available?.version else { return }
        settings.skippedVersion = version
        setAvailable(nil)
    }

    // MARK: Notifications

    private func postNotification(version: String, url: URL) {
        // UNUserNotificationCenter only works inside an app bundle (not under `swift run`).
        guard Bundle.main.bundleURL.pathExtension == "app" else { return }
        let center = UNUserNotificationCenter.current()
        if notificationDelegate == nil {
            let delegate = UpdateNotificationDelegate()
            notificationDelegate = delegate
            center.delegate = delegate
        }
        let content = UNMutableNotificationContent()
        content.title = L("Dostępna nowa wersja Tessellarium", "A new version of Tessellarium is available")
        content.body = L("Wersja \(version) jest gotowa do pobrania. Masz \(installedVersion).",
                         "Version \(version) is ready to download. You have \(installedVersion).")
        content.userInfo = ["url": url.absoluteString]
        let request = UNNotificationRequest(identifier: "update-\(version)", content: content, trigger: nil)

        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }
            center.add(request)
        }
    }
}

/// Opens the release page when the notification is clicked.
final class UpdateNotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let link = response.notification.request.content.userInfo["url"] as? String
        if let link, let url = URL(string: link) {
            Task { @MainActor in NSWorkspace.shared.open(url) }
        }
        completionHandler()
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
}
