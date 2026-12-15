import Foundation

/// Screen families the ready-made layouts are tuned for.
enum ScreenClass: String, CaseIterable, Identifiable {
    /// 16:9 and 16:10 laptops and monitors (13–32″), also portrait monitors.
    case standard
    /// 21:9 ultrawide, typically 34″ 3440×1440.
    case ultrawide
    /// 32:9 super-ultrawide, typically 49″ 5120×1440 (two 27″ screens side by side).
    case superUltrawide

    var id: String { rawValue }

    init(aspect: Double) {
        switch aspect {
        case ..<2.0: self = .standard
        case ..<2.9: self = .ultrawide
        default: self = .superUltrawide
        }
    }

    /// Aspect ratio used for previews.
    var previewAspect: Double {
        switch self {
        case .standard: return 16.0 / 9.0
        case .ultrawide: return 21.0 / 9.0
        case .superUltrawide: return 32.0 / 9.0
        }
    }

    /// Typical width in pixels, used to show how wide each zone really is.
    var referenceWidth: Double {
        switch self {
        case .standard: return 2560
        case .ultrawide: return 3440
        case .superUltrawide: return 5120
        }
    }

    var title: String {
        switch self {
        case .standard: return L("Standardowy 16:9 / 16:10", "Standard 16:9 / 16:10")
        case .ultrawide: return L("34″ ultrawide 21:9", "34″ ultrawide 21:9")
        case .superUltrawide: return L("49″ super ultrawide 32:9", "49″ super ultrawide 32:9")
        }
    }

    var shortTitle: String {
        switch self {
        case .standard: return L("Standardowy", "Standard")
        case .ultrawide: return "34″ 21:9"
        case .superUltrawide: return "49″ 32:9"
        }
    }

    var subtitle: String {
        switch self {
        case .standard: return L("Laptopy i monitory 13–32″, np. 2560×1440", "Laptops and 13–32″ monitors, e.g. 2560×1440")
        case .ultrawide: return L("Zwykle 3440×1440", "Usually 3440×1440")
        case .superUltrawide: return L("Zwykle 5120×1440, jak dwa monitory 27″ obok siebie", "Usually 5120×1440, like two 27″ monitors side by side")
        }
    }
}

/// A ready-made layout for one screen family.
struct LayoutPreset: Identifiable {
    /// One column of the layout: its relative width and how it is split into rows.
    struct Column {
        var width: Double
        var rows: [Double] = [1]
    }

    let id: String
    let screen: ScreenClass
    let name: String
    let hint: String
    let kind: LayoutKind
    let columns: [Column]

    func makeLayout() -> ZoneLayout {
        let totalWidth = columns.reduce(0) { $0 + $1.width }
        var zones: [Zone] = []
        var x = 0.0
        for (index, column) in columns.enumerated() {
            // The last column ends exactly at 1, so rounding never leaves a sliver.
            let w = index == columns.count - 1 ? 1 - x : column.width / totalWidth
            let totalHeight = column.rows.reduce(0, +)
            var y = 0.0
            for (rowIndex, row) in column.rows.enumerated() {
                let h = rowIndex == column.rows.count - 1 ? 1 - y : row / totalHeight
                zones.append(Zone(x: x, y: y, w: w, h: h))
                y += h
            }
            x += w
        }
        return ZoneLayout(name: name, kind: kind, zones: zones)
    }

    /// Column widths in pixels on the family's typical screen, e.g. "1280 · 2560 · 1280 px".
    var pixelSummary: String {
        let total = columns.reduce(0) { $0 + $1.width }
        let widths = columns.map { Int(($0.width / total * screen.referenceWidth).rounded()) }
        return widths.map(String.init).joined(separator: " · ") + " px"
    }
}

enum LayoutPresets {
    static func presets(for screen: ScreenClass) -> [LayoutPreset] {
        all.filter { $0.screen == screen }
    }

    static func preset(id: String) -> LayoutPreset? {
        all.first { $0.id == id }
    }

    private typealias C = LayoutPreset.Column

    static var all: [LayoutPreset] {
        [
            // MARK: Standard 16:9 / 16:10
            LayoutPreset(id: "std-halves", screen: .standard,
                         name: L("Połówki", "Halves"),
                         hint: L("Dwa okna obok siebie", "Two windows side by side"),
                         kind: .columns, columns: [C(width: 1), C(width: 1)]),
            LayoutPreset(id: "std-60-40", screen: .standard,
                         name: L("Główne 60 / 40", "Main 60 / 40"),
                         hint: L("Większe okno robocze i pomocnicze obok", "A larger work window and a helper beside it"),
                         kind: .columns, columns: [C(width: 0.6), C(width: 0.4)]),
            LayoutPreset(id: "std-main-2", screen: .standard,
                         name: L("Główne + 2 po prawej", "Main + 2 on the right"),
                         hint: L("Np. edytor oraz przeglądarka i terminal", "E.g. editor, plus browser and terminal"),
                         kind: .canvas, columns: [C(width: 0.6), C(width: 0.4, rows: [1, 1])]),
            LayoutPreset(id: "std-quarters", screen: .standard,
                         name: L("Ćwiartki 2×2", "Quarters 2×2"),
                         hint: L("Cztery równe okna", "Four equal windows"),
                         kind: .grid, columns: [C(width: 1, rows: [1, 1]), C(width: 1, rows: [1, 1])]),
            LayoutPreset(id: "std-thirds", screen: .standard,
                         name: L("3 kolumny", "3 columns"),
                         hint: L("Dla monitorów 27–32″ 4K", "For 27–32″ 4K monitors"),
                         kind: .columns, columns: [C(width: 1), C(width: 1), C(width: 1)]),
            LayoutPreset(id: "std-half-quarters", screen: .standard,
                         name: L("Połowa + 3 po prawej", "Half + 3 on the right"),
                         hint: L("Główne okno i trzy mniejsze w pionie", "One main window and three smaller ones stacked"),
                         kind: .canvas, columns: [C(width: 1), C(width: 1, rows: [1, 1, 1])]),
            LayoutPreset(id: "std-portrait", screen: .standard,
                         name: L("Monitor pionowy", "Portrait monitor"),
                         hint: L("Góra 60% i dół 40%", "Top 60% and bottom 40%"),
                         kind: .rows, columns: [C(width: 1, rows: [0.6, 0.4])]),

            // MARK: 34″ ultrawide 21:9
            LayoutPreset(id: "uw-focus", screen: .ultrawide,
                         name: L("Fokus 50%", "Focus 50%"),
                         hint: L("Główne okno na środku, wąskie boki", "Main window in the middle, narrow sides"),
                         kind: .focus, columns: [C(width: 1), C(width: 2), C(width: 1)]),
            LayoutPreset(id: "uw-thirds", screen: .ultrawide,
                         name: L("3 równe kolumny", "3 equal columns"),
                         hint: L("Trzy okna o szerokości małego laptopa", "Three windows, each about a small laptop wide"),
                         kind: .columns, columns: [C(width: 1), C(width: 1), C(width: 1)]),
            LayoutPreset(id: "uw-30-40-30", screen: .ultrawide,
                         name: L("30 / 40 / 30", "30 / 40 / 30"),
                         hint: L("Fokus z szerszymi bokami", "Focus with wider sides"),
                         kind: .focus, columns: [C(width: 0.3), C(width: 0.4), C(width: 0.3)]),
            LayoutPreset(id: "uw-halves", screen: .ultrawide,
                         name: L("Połówki", "Halves"),
                         hint: L("Jak dwa monitory 1720 px", "Like two 1720 px monitors"),
                         kind: .columns, columns: [C(width: 1), C(width: 1)]),
            LayoutPreset(id: "uw-two-thirds", screen: .ultrawide,
                         name: L("Szerokie + bok", "Wide + side"),
                         hint: L("2/3 na pracę, 1/3 na czat lub dokumentację", "2/3 for work, 1/3 for chat or docs"),
                         kind: .columns, columns: [C(width: 2), C(width: 1)]),
            LayoutPreset(id: "uw-center-sides", screen: .ultrawide,
                         name: L("Centrum + 4 boczne", "Center + 4 side"),
                         hint: L("Środek 50%, boki podzielone na pół", "50% centre, sides split in half"),
                         kind: .sides, columns: [C(width: 1, rows: [1, 1]), C(width: 2), C(width: 1, rows: [1, 1])]),
            LayoutPreset(id: "uw-half-2", screen: .ultrawide,
                         name: L("Połowa + 2 po prawej", "Half + 2 on the right"),
                         hint: L("Kod po lewej, podgląd i terminal po prawej", "Code on the left, preview and terminal on the right"),
                         kind: .canvas, columns: [C(width: 1), C(width: 1, rows: [1, 1])]),
            LayoutPreset(id: "uw-grid", screen: .ultrawide,
                         name: L("Siatka 2×3", "Grid 2×3"),
                         hint: L("Sześć okien do monitorowania", "Six windows for monitoring"),
                         kind: .grid, columns: [C(width: 1, rows: [1, 1]), C(width: 1, rows: [1, 1]), C(width: 1, rows: [1, 1])]),

            // MARK: 49″ super ultrawide 32:9
            LayoutPreset(id: "suw-halves", screen: .superUltrawide,
                         name: L("Dwa ekrany 27″", "Two 27″ screens"),
                         hint: L("Połówki po 2560 px, jak dwa monitory", "2560 px halves, like two monitors"),
                         kind: .columns, columns: [C(width: 1), C(width: 1)]),
            LayoutPreset(id: "suw-focus", screen: .superUltrawide,
                         name: L("Fokus 50%", "Focus 50%"),
                         hint: L("Pełny ekran 27″ na środku, boki po 1280 px", "A full 27″ screen in the middle, 1280 px sides"),
                         kind: .focus, columns: [C(width: 1), C(width: 2), C(width: 1)]),
            LayoutPreset(id: "suw-thirds", screen: .superUltrawide,
                         name: L("3 kolumny", "3 columns"),
                         hint: L("Trzy okna po ok. 1700 px", "Three windows of about 1700 px"),
                         kind: .columns, columns: [C(width: 1), C(width: 1), C(width: 1)]),
            LayoutPreset(id: "suw-quarters", screen: .superUltrawide,
                         name: L("4 kolumny", "4 columns"),
                         hint: L("Cztery okna po 1280 px", "Four 1280 px windows"),
                         kind: .columns, columns: [C(width: 1), C(width: 1), C(width: 1), C(width: 1)]),
            LayoutPreset(id: "suw-center-sides", screen: .superUltrawide,
                         name: L("Centrum + 4 boczne", "Center + 4 side"),
                         hint: L("Środek 2560 px, po bokach po dwa okna", "2560 px centre, two windows on each side"),
                         kind: .sides, columns: [C(width: 1, rows: [1, 1]), C(width: 2), C(width: 1, rows: [1, 1])]),
            LayoutPreset(id: "suw-30-40-30", screen: .superUltrawide,
                         name: L("30 / 40 / 30", "30 / 40 / 30"),
                         hint: L("Węższy środek, szersze boki na przeglądarkę i czat", "Narrower centre, wider sides for browser and chat"),
                         kind: .focus, columns: [C(width: 0.3), C(width: 0.4), C(width: 0.3)]),
            LayoutPreset(id: "suw-main-2", screen: .superUltrawide,
                         name: L("Główne + 2 kolumny", "Main + 2 columns"),
                         hint: L("Połowa na pracę, dwie kolumny po 1280 px", "Half for work, two 1280 px columns"),
                         kind: .columns, columns: [C(width: 2), C(width: 1), C(width: 1)]),
            LayoutPreset(id: "suw-wide-focus", screen: .superUltrawide,
                         name: L("Szeroki fokus 60%", "Wide focus 60%"),
                         hint: L("Na timeline, arkusze i długie wykresy", "For timelines, spreadsheets and long charts"),
                         kind: .focus, columns: [C(width: 0.2), C(width: 0.6), C(width: 0.2)]),
            LayoutPreset(id: "suw-grid", screen: .superUltrawide,
                         name: L("Siatka 2×4", "Grid 2×4"),
                         hint: L("Osiem okien 1280×720 do monitorowania", "Eight 1280×720 windows for monitoring"),
                         kind: .grid, columns: Array(repeating: C(width: 1, rows: [1, 1]), count: 4)),
        ]
    }
}
