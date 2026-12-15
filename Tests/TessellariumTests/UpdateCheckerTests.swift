import XCTest
@testable import Tessellarium

final class SemanticVersionTests: XCTestCase {
    func testParsing() {
        XCTAssertEqual(SemanticVersion("v1.2.3")?.description, "1.2.3")
        XCTAssertEqual(SemanticVersion("2")?.description, "2.0.0")
        XCTAssertEqual(SemanticVersion(" 1.4 ")?.description, "1.4.0")
        XCTAssertEqual(SemanticVersion("1.0.0-beta.2+build.7")?.description, "1.0.0-beta.2")
        XCTAssertNil(SemanticVersion(""))
        XCTAssertNil(SemanticVersion("latest"))
        XCTAssertNil(SemanticVersion("1..2"))
        XCTAssertNil(SemanticVersion("1.-2.0"))
    }

    func testOrdering() {
        func v(_ s: String) -> SemanticVersion { SemanticVersion(s)! }
        XCTAssertLessThan(v("0.1.0"), v("0.1.1"))
        XCTAssertLessThan(v("0.9.9"), v("0.10.0"))
        XCTAssertLessThan(v("1.9"), v("1.10"))
        XCTAssertLessThan(v("1.0.0-beta"), v("1.0.0"))
        XCTAssertLessThan(v("1.0.0-beta.2"), v("1.0.0-beta.10"))
        XCTAssertEqual(v("1.0"), v("1.0.0"))
        XCTAssertEqual(v("v1.0.0.0"), v("1.0.0"))
        XCTAssertFalse(v("1.0.0") < v("1.0.0-rc.1"))
        XCTAssertFalse(v("2.0.0") < v("1.99.99"))
    }
}

/// Records the requests a checker makes.
final class RequestLog {
    var requests: [URLRequest] = []
}

@MainActor
final class UpdateCheckerTests: XCTestCase {
    private var tempURL: URL!

    override func setUp() async throws {
        tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("tessellarium-tests-\(UUID().uuidString).json")
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: tempURL)
    }

    private func release(_ tag: String, draft: Bool = false, prerelease: Bool = false) -> Data {
        let json: [String: Any] = [
            "tag_name": tag, "name": "Tessellarium \(tag)",
            "html_url": "https://github.com/stelmach-systems/tessellarium/releases/tag/\(tag)",
            "body": "What's new", "draft": draft, "prerelease": prerelease,
        ]
        return try! JSONSerialization.data(withJSONObject: json)
    }

    private func checker(installed: String = "0.1.0", status: Int = 200, body: Data = Data(),
                         log: RequestLog = RequestLog()) -> (UpdateChecker, SettingsStore) {
        let store = SettingsStore(fileURL: tempURL)
        store.settings.updates.notify = false   // no system notifications from tests
        let checker = UpdateChecker(store: store, installedVersion: installed) { request in
            log.requests.append(request)
            let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
            return (body, response)
        }
        return (checker, store)
    }

    func testNewerReleaseIsAnnounced() async {
        let log = RequestLog()
        let (checker, store) = checker(body: release("v0.2.0"), log: log)
        var announced: AvailableUpdate?
        checker.onAvailabilityChange = { announced = $0 }

        await checker.check(userInitiated: false)

        XCTAssertEqual(checker.available?.version, "0.2.0")
        XCTAssertEqual(announced?.version, "0.2.0")
        XCTAssertEqual(checker.available?.pageURL.absoluteString,
                       "https://github.com/stelmach-systems/tessellarium/releases/tag/v0.2.0")
        XCTAssertEqual(checker.available?.notes, "What's new")
        XCTAssertNotNil(store.settings.updates.lastCheck)

        // One anonymous request to the public Releases API, nothing else.
        XCTAssertEqual(log.requests.count, 1)
        XCTAssertEqual(log.requests[0].url?.host, "api.github.com")
        XCTAssertTrue(log.requests[0].url!.path.hasSuffix("/releases/latest"))
        XCTAssertNil(log.requests[0].value(forHTTPHeaderField: "Authorization"))
        XCTAssertNil(log.requests[0].value(forHTTPHeaderField: "Cookie"))
    }

    func testSameOrOlderReleaseIsNotAnnounced() async {
        for tag in ["v0.1.0", "0.0.9", "v0.1.0-rc.1"] {
            let (checker, _) = checker(body: release(tag))
            await checker.check(userInitiated: false)
            XCTAssertNil(checker.available, tag)
            XCTAssertEqual(checker.state, .upToDate, tag)
        }
    }

    func testDraftsAndPreReleasesAreIgnored() async {
        let (a, _) = checker(body: release("v9.0.0", draft: true))
        await a.check(userInitiated: false)
        XCTAssertNil(a.available)

        let (b, _) = checker(body: release("v9.0.0", prerelease: true))
        await b.check(userInitiated: false)
        XCTAssertNil(b.available)
    }

    func testMissingReleasesAndErrorsAreQuiet() async {
        let (notFound, _) = checker(status: 404)
        await notFound.check(userInitiated: false)
        XCTAssertNil(notFound.available)
        XCTAssertEqual(notFound.state, .noReleases)

        let (broken, _) = checker(status: 500)
        await broken.check(userInitiated: false)
        XCTAssertNil(broken.available)
        if case .failed = broken.state {} else { XCTFail("expected .failed") }

        let (garbage, _) = checker(body: Data("not json".utf8))
        await garbage.check(userInitiated: false)
        XCTAssertNil(garbage.available)
    }

    func testSkippedVersionStaysHiddenUntilANewerOne() async {
        let (checker, store) = checker(body: release("v0.2.0"))
        await checker.check(userInitiated: false)
        checker.skipAvailableVersion()
        XCTAssertNil(checker.available)
        XCTAssertEqual(store.settings.updates.skippedVersion, "0.2.0")

        await checker.check(userInitiated: false)
        XCTAssertNil(checker.available, "skipped version must not come back by itself")

        await checker.check(userInitiated: true)
        XCTAssertEqual(checker.available?.version, "0.2.0", "a manual check still shows it")

        checker.apply(try! JSONDecoder().decode(GitHubRelease.self, from: release("v0.3.0")), userInitiated: false)
        XCTAssertEqual(checker.available?.version, "0.3.0")
    }

    func testAutomaticChecksRespectSettingAndInterval() async {
        let log = RequestLog()
        let (checker, store) = checker(body: release("v0.2.0"), log: log)

        store.settings.updates.automaticChecks = false
        await checker.checkIfDue()
        XCTAssertEqual(log.requests.count, 0, "turned off means no network at all")

        store.settings.updates.automaticChecks = true
        await checker.checkIfDue()
        XCTAssertEqual(log.requests.count, 1)

        await checker.checkIfDue(now: Date().addingTimeInterval(60 * 60))
        XCTAssertEqual(log.requests.count, 1, "not again within a day")

        await checker.checkIfDue(now: Date().addingTimeInterval(UpdateChecker.checkInterval + 60))
        XCTAssertEqual(log.requests.count, 2)
    }

    func testOldSettingsFilesGetUpdateDefaults() throws {
        let decoded = try JSONDecoder().decode(AppSettings.self, from: Data(#"{"language":"pl"}"#.utf8))
        XCTAssertTrue(decoded.updates.automaticChecks)
        XCTAssertTrue(decoded.updates.notify)
        XCTAssertNil(decoded.updates.skippedVersion)

        var settings = AppSettings()
        settings.updates.skippedVersion = "1.2.3"
        settings.updates.automaticChecks = false
        let again = try JSONDecoder().decode(AppSettings.self, from: JSONEncoder().encode(settings))
        XCTAssertEqual(again.updates, settings.updates)
    }
}
