import CoreGraphics
import Foundation

/// A zone in normalized coordinates (0...1), origin at the top-left of the screen's usable area.
struct Zone: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var x: Double
    var y: Double
    var w: Double
    var h: Double
}

enum LayoutKind: String, Codable {
    case columns, rows, grid, focus, sides, canvas
}

struct ZoneLayout: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
    var kind: LayoutKind = .canvas
    var zones: [Zone]
    /// Gap in points between zones and around the screen edge.
    var spacing: Double = 10

    static let empty = ZoneLayout(name: "—", zones: [])

    func duplicated() -> ZoneLayout {
        var copy = self
        copy.id = UUID()
        copy.name = name + " (kopia)"
        copy.zones = zones.map { zone in
            var z = zone
            z.id = UUID()
            return z
        }
        return copy
    }
}

enum ModifierKey: String, Codable, CaseIterable, Identifiable {
    case shift, control, option, command

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .shift: return "⇧"
        case .control: return "⌃"
        case .option: return "⌥"
        case .command: return "⌘"
        }
    }

    var title: String {
        switch self {
        case .shift: return "⇧ Shift"
        case .control: return "⌃ Control"
        case .option: return "⌥ Option"
        case .command: return "⌘ Command"
        }
    }

    var cgFlag: CGEventFlags {
        switch self {
        case .shift: return .maskShift
        case .control: return .maskControl
        case .option: return .maskAlternate
        case .command: return .maskCommand
        }
    }
}

struct ZonesSettings: Codable {
    var layouts: [ZoneLayout] = LayoutTemplates.defaultLayouts()
    /// Screen stable ID -> layout ID.
    var screenLayouts: [String: UUID] = [:]
    /// Hold while dragging a window to show zones.
    var dragModifier: ModifierKey = .shift
    /// Hold additionally to span several zones.
    var spanModifier: ModifierKey = .command
    /// Show zones on every window drag; the modifier then turns them off.
    var activateWithoutModifier = false
    var showZoneNumbers = true
    var hotkeysEnabled = true

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = ZonesSettings()
        let decodedLayouts = try c.decodeIfPresent([ZoneLayout].self, forKey: .layouts) ?? []
        layouts = decodedLayouts.isEmpty ? d.layouts : decodedLayouts
        screenLayouts = try c.decodeIfPresent([String: UUID].self, forKey: .screenLayouts) ?? d.screenLayouts
        dragModifier = try c.decodeIfPresent(ModifierKey.self, forKey: .dragModifier) ?? d.dragModifier
        spanModifier = try c.decodeIfPresent(ModifierKey.self, forKey: .spanModifier) ?? d.spanModifier
        activateWithoutModifier = try c.decodeIfPresent(Bool.self, forKey: .activateWithoutModifier) ?? d.activateWithoutModifier
        showZoneNumbers = try c.decodeIfPresent(Bool.self, forKey: .showZoneNumbers) ?? d.showZoneNumbers
        hotkeysEnabled = try c.decodeIfPresent(Bool.self, forKey: .hotkeysEnabled) ?? d.hotkeysEnabled
    }

    func layout(forScreenID id: String, ultrawide: Bool) -> ZoneLayout {
        if let layoutID = screenLayouts[id], let layout = layouts.first(where: { $0.id == layoutID }) {
            return layout
        }
        if ultrawide, let focus = layouts.first(where: { $0.kind == .focus }) {
            return focus
        }
        return layouts.first ?? LayoutTemplates.columns(count: 2)
    }
}
