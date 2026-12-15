import AppKit
import ApplicationServices

/// Thin wrapper over the Accessibility API for reading and moving other apps' windows.
/// All coordinates are AX coordinates (top-left origin).
enum AX {
    static func copy(_ element: AXUIElement, _ attribute: String) -> CFTypeRef? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, attribute as CFString, &value) == .success else { return nil }
        return value
    }

    static func element(_ value: CFTypeRef?) -> AXUIElement? {
        guard let value, CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
        return (value as! AXUIElement)
    }

    static func role(_ element: AXUIElement) -> String? {
        copy(element, kAXRoleAttribute) as? String
    }

    static func pid(_ element: AXUIElement) -> pid_t {
        var pid: pid_t = 0
        AXUIElementGetPid(element, &pid)
        return pid
    }

    static func focusedWindow(pid: pid_t) -> AXUIElement? {
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.5)
        if let window = element(copy(app, kAXFocusedWindowAttribute)) { return window }
        return element(copy(app, kAXMainWindowAttribute))
    }

    /// The top-level window under a screen point.
    static func window(at point: CGPoint) -> AXUIElement? {
        let systemWide = AXUIElementCreateSystemWide()
        AXUIElementSetMessagingTimeout(systemWide, 0.3)
        var hit: AXUIElement?
        guard AXUIElementCopyElementAtPosition(systemWide, Float(point.x), Float(point.y), &hit) == .success,
              var current = hit else { return nil }
        for _ in 0..<25 {
            if role(current) == kAXWindowRole { return current }
            if let window = element(copy(current, kAXWindowAttribute)) { return window }
            guard let parent = element(copy(current, kAXParentAttribute)) else { return nil }
            current = parent
        }
        return nil
    }

    static func frame(of element: AXUIElement) -> CGRect? {
        guard let posValue = copy(element, kAXPositionAttribute),
              let sizeValue = copy(element, kAXSizeAttribute),
              CFGetTypeID(posValue) == AXValueGetTypeID(),
              CFGetTypeID(sizeValue) == AXValueGetTypeID() else { return nil }
        var position = CGPoint.zero
        var size = CGSize.zero
        AXValueGetValue(posValue as! AXValue, .cgPoint, &position)
        AXValueGetValue(sizeValue as! AXValue, .cgSize, &size)
        return CGRect(origin: position, size: size)
    }

    static func setFrame(_ element: AXUIElement, to rect: CGRect) {
        // Apps with "enhanced user interface" on animate every change and fight us; switch it off briefly.
        let app = AXUIElementCreateApplication(pid(element))
        let enhanced = (copy(app, "AXEnhancedUserInterface") as? Bool) ?? false
        if enhanced {
            AXUIElementSetAttributeValue(app, "AXEnhancedUserInterface" as CFString, kCFBooleanFalse)
        }

        var size = rect.size
        var origin = rect.origin
        // Size, then position, then size again: the first resize can be clamped
        // by the old screen when the window moves to another monitor.
        if let value = AXValueCreate(.cgSize, &size) {
            AXUIElementSetAttributeValue(element, kAXSizeAttribute as CFString, value)
        }
        if let value = AXValueCreate(.cgPoint, &origin) {
            AXUIElementSetAttributeValue(element, kAXPositionAttribute as CFString, value)
        }
        if let value = AXValueCreate(.cgSize, &size) {
            AXUIElementSetAttributeValue(element, kAXSizeAttribute as CFString, value)
        }

        if enhanced {
            AXUIElementSetAttributeValue(app, "AXEnhancedUserInterface" as CFString, kCFBooleanTrue)
        }
    }
}
