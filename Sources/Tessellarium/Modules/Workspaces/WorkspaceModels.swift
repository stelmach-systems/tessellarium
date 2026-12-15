import CoreGraphics
import Foundation

/// Where a workspace puts an app's window.
enum WorkspacePlacement: Codable, Hashable {
    /// Leave the window where the app opens it.
    case keep
    /// One or more zones (indices into the screen's Zones layout); several zones = their union.
    case zones([Int])
    /// A position relative to the screen's usable area (0...1, top-left origin).
    case frame(x: Double, y: Double, w: Double, h: Double)
}

/// One app in a workspace.
struct WorkspaceApp: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var bundleID: String
    var name: String
    /// Stable screen ID (NSScreen.stableID) the window belongs on.
    var screenID: String?
    /// Fallback when that monitor is not connected: position in the left-to-right screen order.
    var screenIndex: Int = 0
    var placement: WorkspacePlacement = .keep

    init(id: UUID = UUID(), bundleID: String, name: String, screenID: String? = nil,
         screenIndex: Int = 0, placement: WorkspacePlacement = .keep) {
        self.id = id
        self.bundleID = bundleID
        self.name = name
        self.screenID = screenID
        self.screenIndex = screenIndex
        self.placement = placement
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decodeIfPresent(UUID.self, forKey: .id)) ?? UUID()
        bundleID = try c.decode(String.self, forKey: .bundleID)
        name = (try? c.decodeIfPresent(String.self, forKey: .name)) ?? bundleID
        screenID = try? c.decodeIfPresent(String.self, forKey: .screenID)
        screenIndex = (try? c.decodeIfPresent(Int.self, forKey: .screenIndex)) ?? 0
        placement = (try? c.decodeIfPresent(WorkspacePlacement.self, forKey: .placement)) ?? .keep
    }
}

/// A named set of apps that open together and land in their zones.
struct Workspace: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
    var apps: [WorkspaceApp] = []
    /// Screen stable ID -> Zones layout ID, set before the windows are placed.
    var layouts: [String: UUID] = [:]
    /// Also switch each screen's Zones layout to the one saved with the workspace.
    var applyLayouts = true
    /// Hide every other app after launching.
    var hideOthers = false

    init(id: UUID = UUID(), name: String, apps: [WorkspaceApp] = [], layouts: [String: UUID] = [:],
         applyLayouts: Bool = true, hideOthers: Bool = false) {
        self.id = id
        self.name = name
        self.apps = apps
        self.layouts = layouts
        self.applyLayouts = applyLayouts
        self.hideOthers = hideOthers
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decodeIfPresent(UUID.self, forKey: .id)) ?? UUID()
        name = (try? c.decodeIfPresent(String.self, forKey: .name)) ?? "Workspace"
        apps = (try? c.decodeIfPresent([WorkspaceApp].self, forKey: .apps)) ?? []
        layouts = (try? c.decodeIfPresent([String: UUID].self, forKey: .layouts)) ?? [:]
        applyLayouts = (try? c.decodeIfPresent(Bool.self, forKey: .applyLayouts)) ?? true
        hideOthers = (try? c.decodeIfPresent(Bool.self, forKey: .hideOthers)) ?? false
    }
}

struct WorkspacesSettings: Codable, Equatable {
    var workspaces: [Workspace] = []
    /// Control + Option + Shift + 1…9 launch workspace 1…9.
    var hotkeysEnabled = true

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        workspaces = (try? c.decodeIfPresent([Workspace].self, forKey: .workspaces)) ?? []
        hotkeysEnabled = (try? c.decodeIfPresent(Bool.self, forKey: .hotkeysEnabled)) ?? true
    }
}

/// A connected screen, reduced to what planning needs (keeps the planner free of AppKit).
struct WorkspaceScreen: Equatable {
    var id: String
    /// Usable area in AX coordinates (top-left origin).
    var visible: CGRect
}

/// Pure logic: where windows go and how a captured window is described.
enum WorkspacePlanner {
    /// The screen for an app: its saved monitor, else the same position left to right, else the first.
    static func screen(for app: WorkspaceApp, in screens: [WorkspaceScreen]) -> WorkspaceScreen? {
        if let id = app.screenID, let match = screens.first(where: { $0.id == id }) { return match }
        if screens.indices.contains(app.screenIndex) { return screens[app.screenIndex] }
        return screens.first
    }

    /// The window frame for a placement, or nil to leave the window alone.
    static func target(for placement: WorkspacePlacement, visible: CGRect, layout: ZoneLayout?) -> CGRect? {
        switch placement {
        case .keep:
            return nil
        case let .zones(indices):
            guard let layout else { return nil }
            let rects = ZoneGeometry.rects(for: layout, in: visible)
            let chosen = indices.filter { rects.indices.contains($0) }.map { rects[$0] }
            return ZoneGeometry.union(chosen)
        case let .frame(x, y, w, h):
            let cx = min(max(x, 0), 1), cy = min(max(y, 0), 1)
            let cw = min(max(w, 0.05), 1 - cx), ch = min(max(h, 0.05), 1 - cy)
            guard cw > 0, ch > 0 else { return nil }
            return CGRect(x: (visible.minX + CGFloat(cx) * visible.width).rounded(),
                          y: (visible.minY + CGFloat(cy) * visible.height).rounded(),
                          width: (CGFloat(cw) * visible.width).rounded(),
                          height: (CGFloat(ch) * visible.height).rounded())
        }
    }

    /// Describes a window that is on screen now: the zones it fills, or its relative position.
    static func placement(for frame: CGRect, visible: CGRect, layout: ZoneLayout?) -> WorkspacePlacement {
        if let layout, !layout.zones.isEmpty {
            let rects = ZoneGeometry.rects(for: layout, in: visible)
            let covered = rects.indices.filter { i in
                ZoneGeometry.area(rects[i].intersection(frame)) / max(ZoneGeometry.area(rects[i]), 1) > 0.7
            }
            if let union = ZoneGeometry.union(covered.map { rects[$0] }), ZoneGeometry.iou(union, frame) > 0.8 {
                return .zones(covered.sorted())
            }
        }
        guard visible.width > 0, visible.height > 0 else { return .keep }
        func r(_ v: CGFloat) -> Double { (Double(v) * 1000).rounded() / 1000 }
        let x = min(max((frame.minX - visible.minX) / visible.width, 0), 1)
        let y = min(max((frame.minY - visible.minY) / visible.height, 0), 1)
        let w = min(frame.width / visible.width, 1 - x)
        let h = min(frame.height / visible.height, 1 - y)
        return .frame(x: r(x), y: r(y), w: r(w), h: r(h))
    }

    /// Short human description of a placement.
    static func describe(_ placement: WorkspacePlacement) -> String {
        switch placement {
        case .keep:
            return L("Tam, gdzie otworzy się aplikacja", "Where the app opens it")
        case let .zones(indices):
            let numbers = indices.map { String($0 + 1) }.joined(separator: ", ")
            return indices.count == 1 ? L("Strefa \(numbers)", "Zone \(numbers)") : L("Strefy \(numbers)", "Zones \(numbers)")
        case let .frame(x, y, w, h):
            return L("Własna pozycja", "Custom position")
                + " (\(Int(x * 100))%, \(Int(y * 100))%, \(Int(w * 100))×\(Int(h * 100))%)"
        }
    }

    /// A name that is not used yet: "Workspace 1", "Workspace 2"…
    static func nextName(existing: [Workspace]) -> String {
        let base = L("Obszar roboczy", "Workspace")
        var n = existing.count + 1
        let names = Set(existing.map(\.name))
        while names.contains("\(base) \(n)") { n += 1 }
        return "\(base) \(n)"
    }
}
