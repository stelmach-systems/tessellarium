import AppKit
import Darwin

/// `Tessellarium --bench`: measures the drag hot path, memory and window cleanup,
/// prints JSON, writes it to /tmp/tessellarium-bench.json and quits.
@MainActor
enum Benchmark {
    static func footprintMB() -> Double {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<integer_t>.size)
        let result = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
            }
        }
        return result == KERN_SUCCESS ? Double(info.phys_footprint) / 1_048_576 : -1
    }

    static func run(zones: ZonesModule, openEditor: @escaping () -> Void, openSettings: @escaping () -> Void) {
        Task { @MainActor in
            var report: [String: Any] = [:]
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            report["memoryIdleMB"] = footprintMB()

            // Warm-up, then the measured run.
            _ = zones.runDragBenchmark(iterations: 200)
            report["drag"] = zones.runDragBenchmark(iterations: 6_000)
            try? await Task.sleep(nanoseconds: 300_000_000)
            report["memoryAfterDragMB"] = footprintMB()

            // Open and close the windows several times: memory must not keep growing.
            var cycles: [Double] = []
            for _ in 0..<5 {
                openEditor()
                openSettings()
                try? await Task.sleep(nanoseconds: 400_000_000)
                report["memoryWindowsOpenMB"] = footprintMB()
                WindowRouter.shared.close(id: "editor")
                WindowRouter.shared.close(id: "settings")
                try? await Task.sleep(nanoseconds: 400_000_000)
                cycles.append(footprintMB())
            }
            report["memoryAfterWindowCyclesMB"] = cycles
            report["windowsStillRetained"] = WindowRouter.shared.openWindowCount

            let data = (try? JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys])) ?? Data()
            try? data.write(to: URL(fileURLWithPath: "/tmp/tessellarium-bench.json"))
            print(String(data: data, encoding: .utf8) ?? "{}")
            NSApp.terminate(nil)
        }
    }
}
