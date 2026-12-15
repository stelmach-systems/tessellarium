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
    /// Pinned to the menu bar popover.
    var favorite = false

    static let empty = ZoneLayout(name: "—", zones: [])

    init(id: UUID = UUID(), name: String, kind: LayoutKind = .canvas, zones: [Zone], spacing: Double = 10, favorite: Bool = false) {
        self.id = id
        self.name = name
        self.kind = kind
        self.zones = zones
        self.spacing = spacing
        self.favorite = favorite
    }

    /// Tolerant: files written before a field existed still load.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decodeIfPresent(UUID.self, forKey: .id)) ?? UUID()
        name = (try? c.decodeIfPresent(String.self, forKey: .name)) ?? "—"
        kind = (try? c.decodeIfPresent(LayoutKind.self, forKey: .kind)) ?? .canvas
        zones = try c.decode([Zone].self, forKey: .zones)
        spacing = (try? c.decodeIfPresent(Double.self, forKey: .spacing)) ?? 10
        favorite = (try? c.decodeIfPresent(Bool.self, forKey: .favorite)) ?? false
    }

    /// Layouts shown in the menu: favourites in your order, otherwise the first few.
    /// The active layout is always included so you can see what is selected.
    static func menuSelection(from layouts: [ZoneLayout], active: UUID?, fallbackCount: Int = 8) -> [ZoneLayout] {
        let favorites = layouts.filter(\.favorite)
        var shown = favorites.isEmpty ? Array(layouts.prefix(fallbackCount)) : favorites
        if let active, !shown.contains(where: { $0.id == active }),
           let current = layouts.first(where: { $0.id == active }) {
            shown.append(current)
        }
        return shown
    }

    /// Moves `moving` to the position of `target` (before it when moving up, after it when moving down).
    static func move(_ moving: UUID, onto target: UUID, in layouts: inout [ZoneLayout]) {
        guard moving != target,
              let from = layouts.firstIndex(where: { $0.id == moving }),
              let to = layouts.firstIndex(where: { $0.id == target }) else { return }
        let item = layouts.remove(at: from)
        layouts.insert(item, at: to)
    }

    func duplicated() -> ZoneLayout {
        var copy = self
        copy.id = UUID()
        copy.name = name + L(" (kopia)", " (copy)")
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
