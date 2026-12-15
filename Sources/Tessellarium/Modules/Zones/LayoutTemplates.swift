import Foundation

enum TemplateKind: String, CaseIterable, Identifiable {
    case columns, rows, grid, focus, sides, canvas

    var id: String { rawValue }

    var title: String {
        switch self {
        case .columns: return L("Kolumny", "Columns")
        case .rows: return L("Wiersze", "Rows")
        case .grid: return L("Siatka", "Grid")
        case .focus: return L("Fokus w centrum", "Focus center")
        case .sides: return L("Centrum + boki", "Center + sides")
        case .canvas: return L("Własny canvas", "Free canvas")
        }
    }

    var symbol: String {
        switch self {
        case .columns: return "rectangle.split.3x1"
        case .rows: return "rectangle.split.1x2"
        case .grid: return "rectangle.split.2x2"
        case .focus: return "rectangle.center.inset.filled"
        case .sides: return "rectangle.split.3x3"
        case .canvas: return "square.dashed"
        }
    }
}

enum LayoutTemplates {
    static func defaultLayouts() -> [ZoneLayout] {
        [
            focus(center: 0.5),
            columns(count: 3),
            columns(count: 4),
            sides(center: 0.5),
            columns(count: 2),
            grid(rows: 2, columns: 3),
        ]
    }

    static func make(_ kind: TemplateKind, columns cols: Int, rows: Int, center: Double) -> ZoneLayout {
        switch kind {
        case .columns: return columns(count: cols)
        case .rows: return self.rows(count: rows)
        case .grid: return grid(rows: rows, columns: cols)
        case .focus: return focus(center: center)
        case .sides: return sides(center: center)
        case .canvas: return canvas()
        }
    }

    static func columns(widths: [Double], name: String, kind: LayoutKind = .columns) -> ZoneLayout {
        let total = widths.reduce(0, +)
        var x = 0.0
        let zones = widths.map { width -> Zone in
            let w = width / total
            let zone = Zone(x: x, y: 0, w: w, h: 1)
            x += w
            return zone
        }
        return ZoneLayout(name: name, kind: kind, zones: zones)
    }

    static func columns(count: Int) -> ZoneLayout {
        let n = max(1, count)
        return columns(widths: Array(repeating: 1, count: n), name: L("\(n) \(plural(n, one: "kolumna", few: "kolumny", many: "kolumn"))", n == 1 ? "1 column" : "\(n) columns"))
    }

    static func rows(count: Int) -> ZoneLayout {
        let n = max(1, count)
        let zones = (0..<n).map { i in Zone(x: 0, y: Double(i) / Double(n), w: 1, h: 1 / Double(n)) }
        return ZoneLayout(name: L("\(n) \(plural(n, one: "wiersz", few: "wiersze", many: "wierszy"))", n == 1 ? "1 row" : "\(n) rows"), kind: .rows, zones: zones)
    }

    static func grid(rows: Int, columns: Int) -> ZoneLayout {
        let r = max(1, rows)
        let c = max(1, columns)
        var zones: [Zone] = []
        for row in 0..<r {
            for col in 0..<c {
                zones.append(Zone(x: Double(col) / Double(c), y: Double(row) / Double(r), w: 1 / Double(c), h: 1 / Double(r)))
            }
        }
        return ZoneLayout(name: L("Siatka \(r)×\(c)", "Grid \(r)×\(c)"), kind: .grid, zones: zones)
    }

    /// Wide centre with narrower side columns. Great for ultrawide monitors.
    static func focus(center: Double) -> ZoneLayout {
        let c = min(max(center, 0.2), 0.9)
        let side = (1 - c) / 2
        return columns(widths: [side, c, side], name: L("Fokus w centrum \(Int((c * 100).rounded()))%", "Focus center \(Int((c * 100).rounded()))%"), kind: .focus)
    }

    /// Centre column plus side columns split in two rows each.
    static func sides(center: Double) -> ZoneLayout {
        let c = min(max(center, 0.2), 0.9)
        let side = (1 - c) / 2
        let zones = [
            Zone(x: 0, y: 0, w: side, h: 0.5),
            Zone(x: 0, y: 0.5, w: side, h: 0.5),
            Zone(x: side, y: 0, w: c, h: 1),
            Zone(x: side + c, y: 0, w: side, h: 0.5),
            Zone(x: side + c, y: 0.5, w: side, h: 0.5),
        ]
        return ZoneLayout(name: L("Centrum + boki", "Center + sides"), kind: .sides, zones: zones)
    }

    static func canvas() -> ZoneLayout {
        ZoneLayout(name: L("Własny układ", "Custom layout"), kind: .canvas, zones: [
            Zone(x: 0.05, y: 0.08, w: 0.42, h: 0.84),
            Zone(x: 0.53, y: 0.08, w: 0.42, h: 0.84),
        ])
    }

    private static func plural(_ n: Int, one: String, few: String, many: String) -> String {
        if n == 1 { return one }
        let mod10 = n % 10
        let mod100 = n % 100
        if (2...4).contains(mod10) && !(12...14).contains(mod100) { return few }
        return many
    }
}
