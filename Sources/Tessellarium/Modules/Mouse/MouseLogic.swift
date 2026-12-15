import CoreGraphics
import Foundation

// Pure logic for Mouse Utilities, kept free of AppKit so it can be unit tested.

/// Spots a modifier pressed twice on its own in quick succession (e.g. ⌃ ⌃ to find the mouse).
struct DoubleTapDetector {
    /// Longest gap between the first release and the second press, and longest hold of each press.
    var interval: TimeInterval = 0.4

    private var downAt: TimeInterval?
    private var firstTapAt: TimeInterval?

    /// `isDown`: the watched modifier is now held alone. `isUp`: every modifier is released.
    /// Anything else (another modifier, a key press) breaks the sequence.
    mutating func modifierChanged(watchedAlone: Bool, allReleased: Bool, time: TimeInterval) -> Bool {
        if watchedAlone {
            if let first = firstTapAt, time - first > interval { firstTapAt = nil }
            downAt = time
            return false
        }
        guard allReleased, let down = downAt else {
            reset()
            return false
        }
        downAt = nil
        guard time - down <= interval else {
            firstTapAt = nil
            return false
        }
        if let first = firstTapAt, time - first <= interval * 2 {
            firstTapAt = nil
            return true
        }
        firstTapAt = time
        return false
    }

    mutating func otherInput() {
        reset()
    }

    private mutating func reset() {
        downAt = nil
        firstTapAt = nil
    }
}

/// Spots a quick side-to-side shake of the mouse.
struct ShakeDetector {
    /// Direction changes needed inside `window`.
    var reversalsNeeded = 4
    var window: TimeInterval = 0.7
    /// Ignore small wobbles.
    var minimumTravel: CGFloat = 40

    private var reversals: [TimeInterval] = []
    private var direction: CGFloat = 0
    private var travel: CGFloat = 0

    mutating func moved(dx: CGFloat, time: TimeInterval) -> Bool {
        guard dx != 0 else { return false }
        let sign: CGFloat = dx > 0 ? 1 : -1
        if sign == direction {
            travel += abs(dx)
            return false
        }
        if direction != 0 && travel >= minimumTravel {
            reversals.append(time)
        }
        direction = sign
        travel = abs(dx)
        reversals.removeAll { time - $0 > window }
        if reversals.count >= reversalsNeeded {
            reversals.removeAll()
            return true
        }
        return false
    }
}

enum CrosshairGeometry {
    /// Line segments for crosshairs through `cursor`, clipped to `rect`, leaving a gap of
    /// `gap` points around the cursor. All in the same coordinate space as the inputs.
    static func segments(in rect: CGRect, cursor: CGPoint, gap: CGFloat) -> [(CGPoint, CGPoint)] {
        var out: [(CGPoint, CGPoint)] = []
        let g = max(0, gap)
        if cursor.y >= rect.minY && cursor.y <= rect.maxY {
            let leftEnd = min(cursor.x - g, rect.maxX)
            if leftEnd > rect.minX { out.append((CGPoint(x: rect.minX, y: cursor.y), CGPoint(x: leftEnd, y: cursor.y))) }
            let rightStart = max(cursor.x + g, rect.minX)
            if rightStart < rect.maxX { out.append((CGPoint(x: rightStart, y: cursor.y), CGPoint(x: rect.maxX, y: cursor.y))) }
        }
        if cursor.x >= rect.minX && cursor.x <= rect.maxX {
            let bottomEnd = min(cursor.y - g, rect.maxY)
            if bottomEnd > rect.minY { out.append((CGPoint(x: cursor.x, y: rect.minY), CGPoint(x: cursor.x, y: bottomEnd))) }
            let topStart = max(cursor.y + g, rect.minY)
            if topStart < rect.maxY { out.append((CGPoint(x: cursor.x, y: topStart), CGPoint(x: cursor.x, y: rect.maxY))) }
        }
        return out
    }
}

/// An sRGB colour that can be saved in settings.
struct RGBAColor: Codable, Hashable {
    var red: Double
    var green: Double
    var blue: Double
    var alpha: Double = 1

    static let violet = RGBAColor(red: 0.60, green: 0.38, blue: 1.0)
    static let blue = RGBAColor(red: 0.33, green: 0.58, blue: 1.0)
    static let yellow = RGBAColor(red: 1.0, green: 0.84, blue: 0.2, alpha: 0.75)
    static let pink = RGBAColor(red: 1.0, green: 0.35, blue: 0.55, alpha: 0.75)
    static let red = RGBAColor(red: 1.0, green: 0.25, blue: 0.3)
}

enum FindMouseActivation: String, Codable, CaseIterable, Identifiable {
    case doubleControl, shake, shortcutOnly
    var id: String { rawValue }

    var title: String {
        switch self {
        case .doubleControl: return L("Dwa razy Ctrl", "Press Ctrl twice")
        case .shake: return L("Potrząśnij myszą", "Shake the mouse")
        case .shortcutOnly: return KeyLabels.format(L("Tylko skrót ⌃⌥⇧F", "Only the ⌃⌥⇧F shortcut"))
        }
    }
}

struct MouseSettings: Codable, Equatable {
    var findEnabled = true
    var findActivation: FindMouseActivation = .doubleControl
    var spotlightRadius: Double = 110
    var dimOpacity: Double = 0.55

    var highlighterOn = false
    var leftClickColor: RGBAColor = .yellow
    var rightClickColor: RGBAColor = .pink
    var highlightRadius: Double = 26

    var crosshairsOn = false
    var crosshairColor: RGBAColor = .red
    var crosshairThickness: Double = 3
    var crosshairOpacity: Double = 0.75
    var crosshairGap: Double = 24

    var hotkeysEnabled = true

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = MouseSettings()
        findEnabled = (try? c.decodeIfPresent(Bool.self, forKey: .findEnabled)) ?? d.findEnabled
        findActivation = (try? c.decodeIfPresent(FindMouseActivation.self, forKey: .findActivation)) ?? d.findActivation
        spotlightRadius = (try? c.decodeIfPresent(Double.self, forKey: .spotlightRadius)) ?? d.spotlightRadius
        dimOpacity = (try? c.decodeIfPresent(Double.self, forKey: .dimOpacity)) ?? d.dimOpacity
        highlighterOn = (try? c.decodeIfPresent(Bool.self, forKey: .highlighterOn)) ?? d.highlighterOn
        leftClickColor = (try? c.decodeIfPresent(RGBAColor.self, forKey: .leftClickColor)) ?? d.leftClickColor
        rightClickColor = (try? c.decodeIfPresent(RGBAColor.self, forKey: .rightClickColor)) ?? d.rightClickColor
        highlightRadius = (try? c.decodeIfPresent(Double.self, forKey: .highlightRadius)) ?? d.highlightRadius
        crosshairsOn = (try? c.decodeIfPresent(Bool.self, forKey: .crosshairsOn)) ?? d.crosshairsOn
        crosshairColor = (try? c.decodeIfPresent(RGBAColor.self, forKey: .crosshairColor)) ?? d.crosshairColor
        crosshairThickness = (try? c.decodeIfPresent(Double.self, forKey: .crosshairThickness)) ?? d.crosshairThickness
        crosshairOpacity = (try? c.decodeIfPresent(Double.self, forKey: .crosshairOpacity)) ?? d.crosshairOpacity
        crosshairGap = (try? c.decodeIfPresent(Double.self, forKey: .crosshairGap)) ?? d.crosshairGap
        hotkeysEnabled = (try? c.decodeIfPresent(Bool.self, forKey: .hotkeysEnabled)) ?? d.hotkeysEnabled
    }
}
