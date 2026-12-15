import AppKit
import Darwin

/// `Tessellarium --soak <minutes>`: a long stability run inside the real app.
///
/// Repeats, until the time is up: thousands of synthetic drag events through the real overlay,
/// opening and closing the editor and settings windows, and update checks against a fake
/// GitHub (no network, separate temporary settings). Every cycle samples memory and CPU time.
/// Writes /tmp/tessellarium-soak.json and quits. Never changes the user's settings.
/// The overlay is drawn fully transparent, and the editor/settings windows are only
/// cycled with `--soak-windows`, so the run does not disturb whoever is using the Mac.
@MainActor
enum Soak {
    static func cpuSeconds() -> Double {
        var usage = rusage()
        getrusage(RUSAGE_SELF, &usage)
        let user = Double(usage.ru_utime.tv_sec) + Double(usage.ru_utime.tv_usec) / 1_000_000
        let system = Double(usage.ru_stime.tv_sec) + Double(usage.ru_stime.tv_usec) / 1_000_000
        return user + system
    }

    static func run(minutes: Double, withWindows: Bool = false, zones: ZonesModule,
                    openEditor: @escaping () -> Void, openSettings: @escaping () -> Void) {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            let deadline = Date().addingTimeInterval(minutes * 60)
            let startCPU = cpuSeconds()
            let startWall = Date()

            let tempSettings = FileManager.default.temporaryDirectory
                .appendingPathComponent("tessellarium-soak-\(UUID().uuidString).json")
            let fakeStore = SettingsStore(fileURL: tempSettings)
            fakeStore.settings.updates.notify = false
            let release = #"{"tag_name":"v99.0.0","html_url":"https://example.invalid/r","body":"x","draft":false,"prerelease":false}"#
            let updates = UpdateChecker(store: fakeStore, installedVersion: "0.1.0") { request in
                (Data(release.utf8), HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!)
            }
            defer { try? FileManager.default.removeItem(at: tempSettings) }

            var samples: [[String: Double]] = []
            var cycle = 0
            var dragEvents = 0
            var worstP99 = 0.0
            var worstMax = 0.0
            var updateChecks = 0

            while Date() < deadline {
                cycle += 1
                let drag = zones.runDragBenchmark(iterations: 2_000)
                dragEvents += 2_000
                worstP99 = max(worstP99, drag["updateDragP99Ms"] ?? 0)
                worstMax = max(worstMax, drag["updateDragMaxMs"] ?? 0)

                if withWindows, cycle % 3 == 0 {
                    openEditor()
                    openSettings()
                    try? await Task.sleep(nanoseconds: 300_000_000)
                    WindowRouter.shared.close(id: "editor")
                    WindowRouter.shared.close(id: "settings")
                }

                for _ in 0..<20 {
                    await updates.check(userInitiated: true)
                    updates.skipAvailableVersion()
                    updateChecks += 1
                }

                try? await Task.sleep(nanoseconds: 500_000_000)
                samples.append([
                    "t": Date().timeIntervalSince(startWall),
                    "memoryMB": Benchmark.footprintMB(),
                    "cpuSeconds": cpuSeconds() - startCPU,
                ])
            }

            // Memory trend: compare the first and last quarter, after a warm-up.
            let memory = samples.map { $0["memoryMB"] ?? 0 }
            let quarter = max(1, memory.count / 4)
            func mean(_ values: ArraySlice<Double>) -> Double { values.isEmpty ? 0 : values.reduce(0, +) / Double(values.count) }
            let early = mean(memory.dropFirst(quarter).prefix(quarter))
            let late = mean(memory.suffix(quarter))

            let report: [String: Any] = [
                "minutes": minutes,
                "cycles": cycle,
                "dragEvents": dragEvents,
                "updateChecks": updateChecks,
                "worstUpdateP99ms": worstP99,
                "worstUpdateMaxMs": worstMax,
                "memoryStartMB": memory.first ?? 0,
                "memoryPeakMB": memory.max() ?? 0,
                "memoryEndMB": memory.last ?? 0,
                "memoryGrowthEarlyToLateMB": late - early,
                "windowsStillRetained": WindowRouter.shared.openWindowCount,
                "cpuSecondsTotal": cpuSeconds() - startCPU,
                "samples": samples,
            ]
            let data = (try? JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys])) ?? Data()
            try? data.write(to: URL(fileURLWithPath: "/tmp/tessellarium-soak.json"))
            var summary = report
            summary["samples"] = nil
            let summaryData = (try? JSONSerialization.data(withJSONObject: summary, options: [.prettyPrinted, .sortedKeys])) ?? Data()
            print(String(data: summaryData, encoding: .utf8) ?? "{}")
            NSApp.terminate(nil)
        }
    }
}
