import AppKit
import CoreMedia
import os
@preconcurrency import ScreenCaptureKit

let onTopLog = Logger(subsystem: "io.github.stelmach-systems.Tessellarium", category: "ontop")

/// A floating, view-only live copy of another app's window. It sits above every app
/// because the panel belongs to Tessellarium, which can set its own window level.
@MainActor
final class LivePreview: NSObject {
    let windowID: CGWindowID
    let ownerPID: pid_t
    var onClose: (() -> Void)?

    private var panel: PreviewPanel?
    private var stream: SCStream?
    private var output: FrameReceiver?

    init(windowID: CGWindowID, ownerPID: pid_t) {
        self.windowID = windowID
        self.ownerPID = ownerPID
    }

    /// Screen Recording access; asking shows the macOS prompt once.
    static var hasPermission: Bool { CGPreflightScreenCaptureAccess() }

    static func requestPermission() {
        _ = CGRequestScreenCaptureAccess()
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
            NSWorkspace.shared.open(url)
        }
    }

    func start(opacity: Double, title: String) async -> Bool {
        do {
            let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
            guard let window = content.windows.first(where: { $0.windowID == windowID }) else {
                onTopLog.error("Preview: window \(self.windowID, privacy: .public) not found")
                return false
            }
            let scale = NSScreen.main?.backingScaleFactor ?? 2
            let config = SCStreamConfiguration()
            config.width = max(1, Int(window.frame.width * scale))
            config.height = max(1, Int(window.frame.height * scale))
            config.minimumFrameInterval = CMTime(value: 1, timescale: 30)
            config.showsCursor = false
            config.queueDepth = 3
            config.pixelFormat = kCVPixelFormatType_32BGRA

            let size = PinGeometry.previewSize(for: window.frame.size, max: CGSize(width: 480, height: 360))
            let panel = PreviewPanel(size: size, title: title)
            panel.alphaValue = opacity
            panel.onClose = { [weak self] in self?.stop() }
            panel.onDoubleClick = { [weak self] in self?.focusOriginal() }
            panel.orderFrontRegardless()
            self.panel = panel

            let receiver = FrameReceiver { [weak panel] surface in
                MainActor.assumeIsolated { panel?.show(surface) }
            }
            let stream = SCStream(filter: SCContentFilter(desktopIndependentWindow: window), configuration: config, delegate: receiver)
            try stream.addStreamOutput(receiver, type: .screen, sampleHandlerQueue: receiver.queue)
            try await stream.startCapture()
            self.stream = stream
            self.output = receiver
            return true
        } catch {
            onTopLog.error("Preview could not start: \(error.localizedDescription, privacy: .public)")
            stop()
            return false
        }
    }

    func setOpacity(_ opacity: Double) {
        panel?.alphaValue = opacity
    }

    func stop() {
        if let stream { Task { try? await stream.stopCapture() } }
        stream = nil
        output = nil
        panel?.orderOut(nil)
        panel = nil
        onClose?()
        onClose = nil
    }

    /// Double-click the preview to jump to the real window.
    private func focusOriginal() {
        NSRunningApplication(processIdentifier: ownerPID)?.activate()
    }
}

/// Receives frames on a background queue and hands the pixel surface to the panel.
private final class FrameReceiver: NSObject, SCStreamOutput, SCStreamDelegate, @unchecked Sendable {
    let queue = DispatchQueue(label: "Tessellarium preview frames", qos: .userInteractive)
    private let deliver: @Sendable (IOSurface) -> Void

    init(deliver: @escaping @Sendable (IOSurface) -> Void) {
        self.deliver = deliver
    }

    func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of type: SCStreamOutputType) {
        guard type == .screen, sampleBuffer.isValid,
              let pixels = sampleBuffer.imageBuffer,
              let surface = CVPixelBufferGetIOSurface(pixels)?.takeUnretainedValue() else { return }
        let ioSurface = surface as IOSurface
        let deliver = self.deliver
        DispatchQueue.main.async { deliver(ioSurface) }
    }

    func stream(_ stream: SCStream, didStopWithError error: Error) {
        onTopLog.notice("Preview stream stopped: \(error.localizedDescription, privacy: .public)")
    }
}

/// Borderless floating panel with rounded corners; drag to move, resize from the edges,
/// a close button appears on hover.
private final class PreviewPanel: NSPanel {
    var onClose: (() -> Void)?
    var onDoubleClick: (() -> Void)?
    private let imageLayer = CALayer()
    private let closeButton = NSButton()

    init(size: CGSize, title: String) {
        let origin: CGPoint
        if let screen = NSScreen.main {
            let visible = screen.visibleFrame
            origin = CGPoint(x: visible.maxX - size.width - 24, y: visible.maxY - size.height - 24)
        } else {
            origin = .zero
        }
        super.init(contentRect: CGRect(origin: origin, size: size),
                   styleMask: [.borderless, .resizable, .nonactivatingPanel],
                   backing: .buffered, defer: false)
        self.title = title
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        isMovableByWindowBackground = true
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        contentAspectRatio = size
        minSize = CGSize(width: 120, height: 80)

        let view = PreviewView(frame: CGRect(origin: .zero, size: size))
        view.wantsLayer = true
        view.layer?.cornerRadius = 12
        view.layer?.masksToBounds = true
        view.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.3).cgColor
        imageLayer.contentsGravity = .resizeAspect
        imageLayer.frame = view.bounds
        imageLayer.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
        view.layer?.addSublayer(imageLayer)
        view.onHover = { [weak self] inside in self?.closeButton.isHidden = !inside }
        view.onDoubleClick = { [weak self] in self?.onDoubleClick?() }

        closeButton.bezelStyle = .circular
        closeButton.image = NSImage(systemSymbolName: "xmark.circle.fill", accessibilityDescription: L("Zamknij podgląd", "Close preview"))
        closeButton.isBordered = false
        closeButton.contentTintColor = .white
        closeButton.isHidden = true
        closeButton.target = self
        closeButton.action = #selector(closeClicked)
        closeButton.frame = CGRect(x: 8, y: size.height - 30, width: 22, height: 22)
        closeButton.autoresizingMask = [.maxXMargin, .minYMargin]
        view.addSubview(closeButton)
        contentView = view
    }

    override var canBecomeKey: Bool { true }

    func show(_ surface: IOSurface) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        imageLayer.contents = surface
        CATransaction.commit()
    }

    @objc private func closeClicked() {
        onClose?()
    }
}

private final class PreviewView: NSView {
    var onHover: ((Bool) -> Void)?
    var onDoubleClick: (() -> Void)?

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self))
    }

    override func mouseEntered(with event: NSEvent) { onHover?(true) }
    override func mouseExited(with event: NSEvent) { onHover?(false) }

    override func mouseDown(with event: NSEvent) {
        if event.clickCount == 2 {
            onDoubleClick?()
        } else {
            super.mouseDown(with: event)
        }
    }
}
