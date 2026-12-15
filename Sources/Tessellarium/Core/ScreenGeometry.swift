import AppKit

/// Converts between Cocoa screen coordinates (origin bottom-left of the main
/// display) and Accessibility / CGEvent coordinates (origin top-left).
@MainActor
enum ScreenGeometry {
    static var primaryHeight: CGFloat {
        NSScreen.screens.first?.frame.height ?? 0
    }

    static func flip(_ rect: CGRect) -> CGRect {
        CGRect(x: rect.minX, y: primaryHeight - rect.maxY, width: rect.width, height: rect.height)
    }

    static func axFrame(of screen: NSScreen) -> CGRect { flip(screen.frame) }
    static func axVisibleFrame(of screen: NSScreen) -> CGRect { flip(screen.visibleFrame) }

    static func screen(containingAX point: CGPoint) -> NSScreen? {
        if let hit = NSScreen.screens.first(where: { axFrame(of: $0).contains(point) }) {
            return hit
        }
        return NSScreen.screens.min { a, b in
            distance(point, axFrame(of: a)) < distance(point, axFrame(of: b))
        }
    }

    static func screen(forAXRect rect: CGRect) -> NSScreen? {
        var best: NSScreen?
        var bestArea: CGFloat = 0
        for screen in NSScreen.screens {
            let i = axFrame(of: screen).intersection(rect)
            let area = i.isNull ? 0 : i.width * i.height
            if area > bestArea {
                bestArea = area
                best = screen
            }
        }
        return best ?? screen(containingAX: CGPoint(x: rect.midX, y: rect.midY))
    }

    static func screensLeftToRight() -> [NSScreen] {
        NSScreen.screens.sorted { $0.frame.minX < $1.frame.minX }
    }

    private static func distance(_ p: CGPoint, _ r: CGRect) -> CGFloat {
        let dx = max(r.minX - p.x, 0, p.x - r.maxX)
        let dy = max(r.minY - p.y, 0, p.y - r.maxY)
        return hypot(dx, dy)
    }
}

extension NSScreen {
    var displayID: CGDirectDisplayID {
        (deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? 0
    }

    /// Stable across reboots and reconnects, so layouts stay assigned to the right monitor.
    /// Cached per display ID: it is read on every drag event.
    @MainActor var stableID: String {
        let id = displayID
        if let cached = ScreenIDCache.values[id] { return cached }
        let value = Self.computeStableID(id)
        ScreenIDCache.values[id] = value
        return value
    }

    private static func computeStableID(_ displayID: CGDirectDisplayID) -> String {
        if let uuid = CGDisplayCreateUUIDFromDisplayID(displayID)?.takeRetainedValue(),
           let string = CFUUIDCreateString(nil, uuid) {
            return string as String
        }
        return "display-\(displayID)"
    }

    var aspectRatio: CGFloat {
        visibleFrame.height > 0 ? visibleFrame.width / visibleFrame.height : 16.0 / 10.0
    }

    var isUltrawide: Bool {
        frame.width / max(frame.height, 1) >= 2.1
    }
}

@MainActor
enum ScreenIDCache {
    static var values: [CGDirectDisplayID: String] = [:]
}
