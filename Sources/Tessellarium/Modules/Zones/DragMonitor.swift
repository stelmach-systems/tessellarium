import AppKit
import os

let dragLog = Logger(subsystem: "io.github.stelmach-systems.Tessellarium", category: "drag")

/// Watches the mouse system-wide (listen-only event tap) and reports when the user
/// drags a window by its title bar. Needs the Accessibility permission.
@MainActor
final class DragMonitor {
    enum Event {
        case moved(AXUIElement, CGPoint, CGEventFlags)
        case ended(AXUIElement, CGPoint, CGEventFlags)
    }

    var onEvent: ((Event) -> Void)?

    private var tap: CFMachPort?
    private var source: CFRunLoopSource?

    private var mouseDownPoint: CGPoint?
    private var window: AXUIElement?
    private var initialFrame: CGRect?
    private var lookedUp = false
    private var isMovingWindow = false
    private var stillEvents = 0
    private var lastPoint: CGPoint = .zero
    private var lastFlags: CGEventFlags = []

    var isRunning: Bool { tap != nil }

    @discardableResult
    func start() -> Bool {
        if tap != nil { return true }
        let types: [CGEventType] = [.leftMouseDown, .leftMouseDragged, .leftMouseUp, .flagsChanged]
        let mask = types.reduce(CGEventMask(0)) { $0 | (CGEventMask(1) << CGEventMask($1.rawValue)) }
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: mask,
            callback: dragTapCallback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            dragLog.error("Event tap could not be created (trusted: \(AXIsProcessTrusted(), privacy: .public))")
            return false
        }
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        self.tap = tap
        self.source = source
        dragLog.info("Event tap started")
        return true
    }

    func stop() {
        if let tap {
            CGEvent.tapEnable(tap: tap, enable: false)
            CFMachPortInvalidate(tap)
        }
        if let source {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        }
        tap = nil
        source = nil
        reset()
    }

    private func reset() {
        mouseDownPoint = nil
        window = nil
        initialFrame = nil
        lookedUp = false
        isMovingWindow = false
        stillEvents = 0
    }

    fileprivate func handle(type: CGEventType, event: CGEvent) {
        switch type {
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            dragLog.notice("Event tap was disabled by the system (\(type.rawValue, privacy: .public)); re-enabling")
            if let tap { CGEvent.tapEnable(tap: tap, enable: true) }

        case .leftMouseDown:
            reset()
            mouseDownPoint = event.location

        case .leftMouseDragged:
            lastPoint = event.location
            lastFlags = event.flags
            if !lookedUp, let start = mouseDownPoint {
                // Look the window up lazily on the first drag, so plain clicks cost nothing.
                lookedUp = true
                if let w = AX.window(at: start), AX.pid(w) != getpid() {
                    window = w
                    initialFrame = AX.frame(of: w)
                } else {
                    dragLog.debug("No window found under the mouse at drag start")
                }
            }
            guard let w = window else { return }
            if !isMovingWindow {
                guard let f0 = initialFrame, let f = AX.frame(of: w) else { return }
                let resized = abs(f.width - f0.width) > 1 || abs(f.height - f0.height) > 1
                if resized {
                    window = nil // resizing an edge, not moving
                    return
                }
                if abs(f.minX - f0.minX) > 1 || abs(f.minY - f0.minY) > 1 {
                    isMovingWindow = true
                    dragLog.debug("Window drag began (pid \(AX.pid(w), privacy: .public))")
                } else {
                    stillEvents += 1
                    if stillEvents > 20 { window = nil } // e.g. selecting text
                    return
                }
            }
            onEvent?(.moved(w, lastPoint, lastFlags))

        case .flagsChanged:
            lastFlags = event.flags
            if isMovingWindow, let w = window {
                onEvent?(.moved(w, lastPoint, lastFlags))
            }

        case .leftMouseUp:
            if isMovingWindow, let w = window {
                onEvent?(.ended(w, event.location, event.flags))
            }
            reset()

        default:
            break
        }
    }
}

private func dragTapCallback(
    proxy: CGEventTapProxy,
    type: CGEventType,
    event: CGEvent,
    refcon: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    if let refcon {
        let monitor = Unmanaged<DragMonitor>.fromOpaque(refcon).takeUnretainedValue()
        MainActor.assumeIsolated {
            monitor.handle(type: type, event: event)
        }
    }
    return Unmanaged.passUnretained(event)
}
