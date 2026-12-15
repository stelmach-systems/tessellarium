import CoreGraphics
import Foundation

/// How a window is kept on top. macOS has no public way to set another app's window level,
/// so there are two workarounds.
enum PinMode: String, Codable, CaseIterable, Identifiable {
    /// The real window is raised again whenever something else comes to the front. Fully usable.
    case raise
    /// A live, view-only copy floats above everything (ScreenCaptureKit, needs Screen Recording).
    case preview

    var id: String { rawValue }

    var title: String {
        switch self {
        case .raise: return L("Na wierzchu", "On top")
        case .preview: return L("Podgląd na żywo", "Live preview")
        }
    }
}

struct OnTopSettings: Codable, Equatable {
    var showBorder = true
    var borderColor: RGBAColor = .violet
    var borderWidth: Double = 4
    var hotkeysEnabled = true
    var previewOpacity: Double = 1

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = OnTopSettings()
        showBorder = (try? c.decodeIfPresent(Bool.self, forKey: .showBorder)) ?? d.showBorder
        borderColor = (try? c.decodeIfPresent(RGBAColor.self, forKey: .borderColor)) ?? d.borderColor
        borderWidth = (try? c.decodeIfPresent(Double.self, forKey: .borderWidth)) ?? d.borderWidth
        hotkeysEnabled = (try? c.decodeIfPresent(Bool.self, forKey: .hotkeysEnabled)) ?? d.hotkeysEnabled
        previewOpacity = (try? c.decodeIfPresent(Double.self, forKey: .previewOpacity)) ?? d.previewOpacity
    }
}

/// The list of pinned windows, kept apart from AppKit so the rules can be tested.
/// `Key` identifies a window (its CGWindowID in the app).
struct PinList<Key: Hashable> {
    struct Entry {
        var key: Key
        var mode: PinMode
    }

    private(set) var entries: [Entry] = []

    var isEmpty: Bool { entries.isEmpty }

    func mode(of key: Key) -> PinMode? {
        entries.first { $0.key == key }?.mode
    }

    /// Pinning a pinned window again in the same mode unpins it; in the other mode it switches.
    /// Returns the window's new mode, or nil when it is no longer pinned.
    @discardableResult
    mutating func toggle(_ key: Key, mode: PinMode) -> PinMode? {
        if let index = entries.firstIndex(where: { $0.key == key }) {
            if entries[index].mode == mode {
                entries.remove(at: index)
                return nil
            }
            entries[index].mode = mode
            return mode
        }
        entries.append(Entry(key: key, mode: mode))
        return mode
    }

    mutating func remove(_ key: Key) {
        entries.removeAll { $0.key == key }
    }

    /// Drops windows that no longer exist.
    mutating func prune(alive: (Key) -> Bool) -> [Key] {
        let dead = entries.filter { !alive($0.key) }.map(\.key)
        entries.removeAll { !alive($0.key) }
        return dead
    }

    /// Windows to raise, oldest pin first, so the newest ends up on top.
    var raiseOrder: [Key] {
        entries.filter { $0.mode == .raise }.map(\.key)
    }
}

enum PinGeometry {
    /// Fits a preview of `source` size into at most `maxSize`, keeping the aspect ratio.
    static func previewSize(for source: CGSize, max maxSize: CGSize) -> CGSize {
        guard source.width > 0, source.height > 0 else { return maxSize }
        let scale = min(1, min(maxSize.width / source.width, maxSize.height / source.height))
        return CGSize(width: (source.width * scale).rounded(), height: (source.height * scale).rounded())
    }

    /// The border's frame: the window's frame grown by half the line width on each side.
    static func borderFrame(around window: CGRect, width: CGFloat) -> CGRect {
        window.insetBy(dx: -width, dy: -width)
    }
}
