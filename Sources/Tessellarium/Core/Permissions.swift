import AppKit
import ApplicationServices

/// Tracks the Accessibility permission, which window moving and the drag tap need.
/// Polls only while the permission is missing; once granted it stays idle and
/// re-checks only when the system broadcasts an Accessibility change.
@MainActor
final class Permissions: ObservableObject {
    static let shared = Permissions()

    @Published private(set) var isTrusted: Bool = AXIsProcessTrusted()
    private var timer: Timer?
    private var observer: NSObjectProtocol?

    func request() {
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        setTrusted(AXIsProcessTrustedWithOptions(options))
    }

    func openSystemSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    func startMonitoring() {
        if observer == nil {
            observer = DistributedNotificationCenter.default().addObserver(
                forName: NSNotification.Name("com.apple.accessibility.api"),
                object: nil,
                queue: .main
            ) { _ in
                // The TCC database is updated slightly after the notification.
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 400_000_000)
                    Permissions.shared.refresh()
                }
            }
        }
        updatePolling()
    }

    func refresh() {
        setTrusted(AXIsProcessTrusted())
    }

    private func setTrusted(_ trusted: Bool) {
        if trusted != isTrusted { isTrusted = trusted }
        updatePolling()
    }

    private func updatePolling() {
        if isTrusted {
            timer?.invalidate()
            timer = nil
        } else if timer == nil {
            let timer = Timer(timeInterval: 1.5, repeats: true) { _ in
                Task { @MainActor in Permissions.shared.refresh() }
            }
            timer.tolerance = 0.5
            RunLoop.main.add(timer, forMode: .common)
            self.timer = timer
        }
    }
}
