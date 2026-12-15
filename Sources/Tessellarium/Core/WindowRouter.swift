import AppKit
import SwiftUI

/// App-wide actions any module or view can trigger.
@MainActor
enum AppActions {
    static var openEditor: () -> Void = {}
    static var openSettings: () -> Void = {}
    static var closePopover: () -> Void = {}
}

/// Opens (or brings forward) the app's glass-styled SwiftUI windows.
@MainActor
final class WindowRouter {
    static let shared = WindowRouter()
    private var windows: [String: NSWindow] = [:]
    private var closeObservers: [String: NSObjectProtocol] = [:]

    var openWindowCount: Int { windows.count }

    func open<Content: View>(id: String, title: String, size: CGSize, content: () -> Content) {
        NSApp.activate(ignoringOtherApps: true)
        if let window = windows[id] {
            window.makeKeyAndOrderFront(nil)
            return
        }
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = title
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isOpaque = false
        window.backgroundColor = .clear
        window.isReleasedWhenClosed = false
        window.isMovableByWindowBackground = false

        let host = NSHostingView(rootView: content())
        host.sizingOptions = [.minSize]
        window.contentView = host
        window.setContentSize(size)
        window.center()
        window.makeKeyAndOrderFront(nil)
        windows[id] = window

        // Free the SwiftUI view tree when the window closes; it is rebuilt on next open.
        closeObservers[id] = NotificationCenter.default.addObserver(
            forName: NSWindow.willCloseNotification,
            object: window,
            queue: .main
        ) { _ in
            Task { @MainActor in WindowRouter.shared.release(id: id) }
        }
    }

    func close(id: String) {
        windows[id]?.close()
    }

    private func release(id: String) {
        if let observer = closeObservers.removeValue(forKey: id) {
            NotificationCenter.default.removeObserver(observer)
        }
        if let window = windows.removeValue(forKey: id) {
            window.contentView = nil
        }
    }
}
