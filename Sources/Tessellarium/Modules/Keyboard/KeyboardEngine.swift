import AppKit
import os

let keyboardLog = Logger(subsystem: "io.github.stelmach-systems.Tessellarium", category: "keyboard")

/// Owns the keyboard event tap. The tap runs on its own thread, so a busy main thread
/// (an open settings window, a layout being edited) can never slow down typing.
/// The rules are handed over through a lock; everything else lives on the tap thread.
final class KeyboardEngine: @unchecked Sendable {
    /// Marks events this engine creates, so its own tap lets them through untouched.
    static let marker: Int64 = 0x5445_5353_4B42 // "TESSKB"

    private struct Shared {
        var rules = CompiledRules()
        var generation = 0
        var recorder: (@Sendable (KeyCombo) -> Void)?
    }

    private let shared = OSAllocatedUnfairLock(initialState: Shared())

    // Tap thread only.
    private var core = RemapCore()
    private var seenGeneration = -1

    // Main thread only.
    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    private var runLoop: CFRunLoop?
    private var watchdog: Timer?

    private let eventSource: CGEventSource? = {
        let source = CGEventSource(stateID: .privateState)
        source?.userData = KeyboardEngine.marker
        return source
    }()

    var isRunning: Bool { tap != nil }

    // MARK: Rules and recording

    func setRules(_ rules: CompiledRules) {
        shared.withLock {
            guard $0.rules != rules else { return }
            $0.rules = rules
            $0.generation += 1
        }
    }

    /// The next key press goes to `handler` (on the main thread) instead of to the apps.
    func beginRecording(_ handler: @escaping @Sendable (KeyCombo) -> Void) {
        shared.withLock { $0.recorder = handler }
    }

    func cancelRecording() {
        shared.withLock { $0.recorder = nil }
    }

    // MARK: Lifecycle

    @MainActor
    @discardableResult
    func start() -> Bool {
        if tap != nil { return true }
        let types: [CGEventType] = [.keyDown, .keyUp, .flagsChanged,
                                    .leftMouseDown, .leftMouseUp, .rightMouseDown, .rightMouseUp,
                                    .otherMouseDown, .otherMouseUp]
        let mask = types.reduce(CGEventMask(0)) { $0 | (CGEventMask(1) << CGEventMask($1.rawValue)) }
        // The HID tap sees keys before the system's own shortcuts (⌘Tab, ⌃←), so they can be remapped too.
        guard let tap = CGEvent.tapCreate(
            tap: .cghidEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: keyboardTapCallback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            keyboardLog.error("Keyboard tap could not be created (trusted: \(AXIsProcessTrusted(), privacy: .public))")
            return false
        }
        CGEvent.tapEnable(tap: tap, enable: false) // until its thread is ready to answer
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)!
        // No tap thread is running yet, so the remapper can start clean from here.
        core = RemapCore()
        seenGeneration = -1
        self.tap = tap
        self.source = source

        let ready = DispatchSemaphore(value: 0)
        let box = RunLoopBox()
        let thread = Thread {
            let loop = CFRunLoopGetCurrent()!
            CFRunLoopAddSource(loop, source, .commonModes)
            box.loop = loop
            ready.signal()
            CFRunLoopRun() // returns once the tap is invalidated
        }
        thread.name = "Tessellarium keyboard"
        thread.qualityOfService = .userInteractive
        thread.start()
        ready.wait()
        runLoop = box.loop
        CGEvent.tapEnable(tap: tap, enable: true)
        keyboardLog.info("Keyboard tap started")
        startWatchdog()
        return true
    }

    @MainActor
    func stop() {
        watchdog?.invalidate()
        watchdog = nil
        if let tap {
            CGEvent.tapEnable(tap: tap, enable: false)
            CFMachPortInvalidate(tap)
        }
        if let runLoop, let source {
            CFRunLoopRemoveSource(runLoop, source, .commonModes)
            CFRunLoopStop(runLoop)
        }
        tap = nil
        source = nil
        runLoop = nil
        keyboardLog.info("Keyboard tap stopped")
    }

    /// macOS switches a tap off after a slow callback or during secure input, and the notice
    /// can be missed, so check every few seconds as the drag monitor does.
    @MainActor
    private func startWatchdog() {
        watchdog?.invalidate()
        let timer = Timer(timeInterval: 3, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.checkTap() }
        }
        timer.tolerance = 1
        RunLoop.main.add(timer, forMode: .common)
        watchdog = timer
    }

    @MainActor
    private func checkTap() {
        guard let tap else { return }
        if !CFMachPortIsValid(tap) {
            keyboardLog.notice("Keyboard tap became invalid; recreating")
            stop()
            start()
        } else if !CGEvent.tapIsEnabled(tap: tap) {
            keyboardLog.notice("Keyboard tap was off; re-enabling")
            CGEvent.tapEnable(tap: tap, enable: true)
        }
    }

    // MARK: Tap thread

    fileprivate func handle(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        switch type {
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            keyboardLog.notice("Keyboard tap was disabled by the system (\(type.rawValue, privacy: .public)); re-enabling")
            if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
            return Unmanaged.passUnretained(event)
        default:
            break
        }
        if event.getIntegerValueField(.eventSourceUserData) == Self.marker {
            return Unmanaged.passUnretained(event)
        }

        let (rules, generation, recorder) = shared.withLock { ($0.rules, $0.generation, $0.recorder) }
        if generation != seenGeneration {
            seenGeneration = generation
            core.rules = rules
        }

        let keyCode = UInt16(truncatingIfNeeded: event.getIntegerValueField(.keyboardEventKeycode))
        let flags = event.flags.rawValue

        if let recorder, type == .keyDown {
            shared.withLock { $0.recorder = nil }
            let combo = KeyCombo(keyCode, KeyModifiers(eventFlags: flags))
            DispatchQueue.main.async { recorder(combo) }
            return nil
        }
        if recorder != nil, type == .keyUp {
            return nil
        }

        let input: KeyInput
        let time = TimeInterval(event.timestamp) / 1_000_000_000
        switch type {
        case .keyDown:
            input = KeyInput(kind: .keyDown, keyCode: keyCode, flags: flags,
                             isRepeat: event.getIntegerValueField(.keyboardEventAutorepeat) != 0, time: time)
        case .keyUp:
            input = KeyInput(kind: .keyUp, keyCode: keyCode, flags: flags, time: time)
        case .flagsChanged:
            input = KeyInput(kind: .flagsChanged, keyCode: keyCode, flags: flags, time: time)
        default:
            input = KeyInput(kind: .mouse, flags: flags, time: time)
        }

        let result = core.process(input)

        for key in result.post {
            makeEvent(key, timestamp: event.timestamp)?.tapPostEvent(proxy)
        }
        if !result.postLater.isEmpty {
            let keys = result.postLater
            // After the modifier release has gone through, as if typed a moment later.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) { [weak self] in
                guard let self else { return }
                for key in keys { self.makeEvent(key, timestamp: nil)?.post(tap: .cghidEventTap) }
            }
        }

        switch result.disposition {
        case .pass:
            return Unmanaged.passUnretained(event)
        case .drop:
            return nil
        case let .setFlags(newFlags):
            event.flags = CGEventFlags(rawValue: newFlags)
            return Unmanaged.passUnretained(event)
        case let .setModifier(newKeyCode, newFlags):
            event.setIntegerValueField(.keyboardEventKeycode, value: Int64(newKeyCode))
            event.flags = CGEventFlags(rawValue: newFlags)
            return Unmanaged.passUnretained(event)
        case let .replace(key):
            guard let replacement = makeEvent(key, timestamp: event.timestamp) else {
                return Unmanaged.passUnretained(event)
            }
            // A new event returned from a tap is released by the system along with the original.
            return Unmanaged.passRetained(replacement)
        }
    }

    /// A fresh key event, so its characters come from the new key and not the old one.
    private func makeEvent(_ key: SyntheticKey, timestamp: CGEventTimestamp?) -> CGEvent? {
        guard let event = CGEvent(keyboardEventSource: eventSource, virtualKey: key.keyCode, keyDown: key.kind != .up) else {
            return nil
        }
        if key.kind == .flags { event.type = .flagsChanged }
        event.flags = CGEventFlags(rawValue: key.flags)
        if key.isRepeat { event.setIntegerValueField(.keyboardEventAutorepeat, value: 1) }
        event.setIntegerValueField(.eventSourceUserData, value: Self.marker)
        if let timestamp { event.timestamp = timestamp }
        return event
    }
}

private final class RunLoopBox: @unchecked Sendable {
    var loop: CFRunLoop?
}

private func keyboardTapCallback(
    proxy: CGEventTapProxy,
    type: CGEventType,
    event: CGEvent,
    refcon: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    guard let refcon else { return Unmanaged.passUnretained(event) }
    let engine = Unmanaged<KeyboardEngine>.fromOpaque(refcon).takeUnretainedValue()
    return engine.handle(proxy: proxy, type: type, event: event)
}
