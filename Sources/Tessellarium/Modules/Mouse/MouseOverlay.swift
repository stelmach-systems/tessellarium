import AppKit
import QuartzCore

/// Click-through, transparent windows (one per screen) that draw the spotlight,
/// click rings and crosshairs. They exist only while something is shown.
@MainActor
final class MouseOverlay {
    private var views: [MouseOverlayView] = []
    private var screenObserver: NSObjectProtocol?

    private(set) var spotlightVisible = false
    private var crosshairsVisible = false
    private var activeRipples = 0

    /// Set by tests and benchmarks so nothing appears on screen.
    static var invisibleForTesting = false

    init() {
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.rebuild() }
        }
    }

    // MARK: Windows

    private var needsWindows: Bool { spotlightVisible || crosshairsVisible || activeRipples > 0 }

    private func ensureWindows() {
        guard views.isEmpty else { return }
        for screen in NSScreen.screens {
            let window = MouseOverlayWindow(screen: screen)
            let view = MouseOverlayView(frame: CGRect(origin: .zero, size: screen.frame.size))
            view.screenFrame = screen.frame
            window.contentView = view
            if Self.invisibleForTesting { window.alphaValue = 0 }
            window.orderFrontRegardless()
            views.append(view)
        }
    }

    private func releaseWindowsIfIdle() {
        guard !needsWindows else { return }
        for view in views { view.window?.orderOut(nil) }
        views.removeAll()
    }

    private func rebuild() {
        guard !views.isEmpty else { return }
        for view in views { view.window?.orderOut(nil) }
        views.removeAll()
        if needsWindows { ensureWindows() }
    }

    // MARK: Find my mouse

    func showSpotlight(at point: CGPoint, radius: CGFloat, dim: CGFloat) {
        spotlightVisible = true
        ensureWindows()
        for view in views { view.showSpotlight(at: point, radius: radius, dim: dim) }
    }

    func moveSpotlight(to point: CGPoint) {
        guard spotlightVisible else { return }
        for view in views { view.moveSpotlight(to: point) }
    }

    func hideSpotlight() {
        guard spotlightVisible else { return }
        spotlightVisible = false
        for view in views { view.hideSpotlight() }
        // Let the fade finish before the windows go.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            MainActor.assumeIsolated { self?.releaseWindowsIfIdle() }
        }
    }

    // MARK: Click highlighter

    func ripple(at point: CGPoint, color: NSColor, radius: CGFloat) {
        activeRipples += 1
        ensureWindows()
        for view in views where view.screenFrame.insetBy(dx: -radius, dy: -radius).contains(point) {
            view.ripple(at: point, color: color, radius: radius)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + MouseOverlayView.rippleDuration + 0.05) { [weak self] in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.activeRipples -= 1
                self.releaseWindowsIfIdle()
            }
        }
    }

    // MARK: Crosshairs

    func showCrosshairs(at point: CGPoint, color: NSColor, thickness: CGFloat, gap: CGFloat) {
        crosshairsVisible = true
        ensureWindows()
        for view in views { view.setCrosshairs(at: point, color: color, thickness: thickness, gap: gap) }
    }

    func moveCrosshairs(to point: CGPoint) {
        guard crosshairsVisible else { return }
        for view in views { view.moveCrosshairs(to: point) }
    }

    func hideCrosshairs() {
        guard crosshairsVisible else { return }
        crosshairsVisible = false
        for view in views { view.clearCrosshairs() }
        releaseWindowsIfIdle()
    }

    func hideAll() {
        spotlightVisible = false
        crosshairsVisible = false
        activeRipples = 0
        releaseWindowsIfIdle()
    }
}

final class MouseOverlayWindow: NSPanel {
    init(screen: NSScreen) {
        super.init(contentRect: screen.frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = true
        level = .screenSaver
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        setFrame(screen.frame, display: false)
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

/// Draws with Core Animation layers, so following the mouse only moves paths and never redraws the view.
final class MouseOverlayView: NSView {
    static let rippleDuration: TimeInterval = 0.45

    /// This view's screen in global AppKit coordinates (origin bottom-left of the main screen).
    var screenFrame: CGRect = .zero

    private let dimLayer = CAShapeLayer()
    private let crosshairLayer = CAShapeLayer()
    private var spotlightRadius: CGFloat = 100
    private var crosshairGap: CGFloat = 0

    override init(frame: NSRect) {
        super.init(frame: frame)
        layer = CALayer() // layer-hosting: set the layer before turning layers on
        wantsLayer = true
        dimLayer.fillRule = .evenOdd
        dimLayer.fillColor = NSColor.black.cgColor
        dimLayer.opacity = 0
        crosshairLayer.fillColor = nil
        crosshairLayer.lineCap = .butt
        layer?.addSublayer(dimLayer)
        layer?.addSublayer(crosshairLayer)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    private func local(_ global: CGPoint) -> CGPoint {
        CGPoint(x: global.x - screenFrame.minX, y: global.y - screenFrame.minY)
    }

    private func withoutAnimation(_ body: () -> Void) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        body()
        CATransaction.commit()
    }

    // MARK: Spotlight

    private func spotlightPath(center: CGPoint, radius: CGFloat) -> CGPath {
        let path = CGMutablePath()
        path.addRect(bounds)
        path.addEllipse(in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
        return path
    }

    func showSpotlight(at global: CGPoint, radius: CGFloat, dim: CGFloat) {
        spotlightRadius = radius
        let center = local(global)
        withoutAnimation {
            dimLayer.frame = bounds
            dimLayer.path = spotlightPath(center: center, radius: radius)
        }
        // Shrinks onto the cursor and fades in, so the eye is drawn to it.
        let shrink = CABasicAnimation(keyPath: "path")
        shrink.fromValue = spotlightPath(center: center, radius: max(bounds.width, bounds.height))
        shrink.toValue = dimLayer.path
        shrink.duration = 0.35
        shrink.timingFunction = CAMediaTimingFunction(name: .easeOut)
        dimLayer.add(shrink, forKey: "shrink")
        dimLayer.opacity = Float(dim)
    }

    func moveSpotlight(to global: CGPoint) {
        withoutAnimation {
            dimLayer.removeAnimation(forKey: "shrink")
            dimLayer.path = spotlightPath(center: local(global), radius: spotlightRadius)
        }
    }

    func hideSpotlight() {
        dimLayer.opacity = 0 // implicit fade
    }

    // MARK: Ripples

    func ripple(at global: CGPoint, color: NSColor, radius: CGFloat) {
        let ring = CAShapeLayer()
        let p = local(global)
        ring.frame = CGRect(x: p.x - radius, y: p.y - radius, width: radius * 2, height: radius * 2)
        ring.path = CGPath(ellipseIn: ring.bounds, transform: nil)
        ring.fillColor = color.withAlphaComponent(color.alphaComponent * 0.45).cgColor
        ring.strokeColor = color.cgColor
        ring.lineWidth = 3
        ring.opacity = 0
        layer?.addSublayer(ring)

        let scale = CABasicAnimation(keyPath: "transform.scale")
        scale.fromValue = 0.4
        scale.toValue = 1.25
        let fade = CAKeyframeAnimation(keyPath: "opacity")
        fade.values = [0, 1, 0]
        fade.keyTimes = [0, 0.2, 1]
        let group = CAAnimationGroup()
        group.animations = [scale, fade]
        group.duration = Self.rippleDuration
        group.timingFunction = CAMediaTimingFunction(name: .easeOut)
        ring.add(group, forKey: "ripple")
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.rippleDuration) {
            ring.removeFromSuperlayer()
        }
    }

    // MARK: Crosshairs

    func setCrosshairs(at global: CGPoint, color: NSColor, thickness: CGFloat, gap: CGFloat) {
        crosshairGap = gap
        withoutAnimation {
            crosshairLayer.frame = bounds
            crosshairLayer.strokeColor = color.cgColor
            crosshairLayer.lineWidth = thickness
            crosshairLayer.isHidden = false
        }
        moveCrosshairs(to: global)
    }

    func moveCrosshairs(to global: CGPoint) {
        let path = CGMutablePath()
        for (a, b) in CrosshairGeometry.segments(in: bounds, cursor: local(global), gap: crosshairGap) {
            path.move(to: a)
            path.addLine(to: b)
        }
        withoutAnimation { crosshairLayer.path = path }
    }

    func clearCrosshairs() {
        withoutAnimation {
            crosshairLayer.path = nil
            crosshairLayer.isHidden = true
        }
    }
}

extension RGBAColor {
    var nsColor: NSColor {
        NSColor(srgbRed: red, green: green, blue: blue, alpha: alpha)
    }

    init(_ color: NSColor) {
        let c = color.usingColorSpace(.sRGB) ?? color
        self.init(red: Double(c.redComponent), green: Double(c.greenComponent),
                  blue: Double(c.blueComponent), alpha: Double(c.alphaComponent))
    }
}
