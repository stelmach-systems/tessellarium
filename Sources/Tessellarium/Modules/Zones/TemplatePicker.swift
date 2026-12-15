import SwiftUI

struct TemplatePicker: View {
    var aspect: CGFloat
    var onCreate: (ZoneLayout) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var mode: Mode = .presets
    @State private var screenClass: ScreenClass
    @State private var presetID: String
    @State private var kind: TemplateKind = .focus
    @State private var columns = 3
    @State private var rows = 2
    @State private var center = 0.5

    enum Mode: Hashable { case presets, builder }

    init(aspect: CGFloat, onCreate: @escaping (ZoneLayout) -> Void) {
        self.aspect = aspect
        self.onCreate = onCreate
        let screen = ScreenClass(aspect: Double(aspect))
        _screenClass = State(initialValue: screen)
        _presetID = State(initialValue: LayoutPresets.presets(for: screen).first?.id ?? "")
    }

    private var generated: ZoneLayout {
        switch mode {
        case .presets:
            return LayoutPresets.preset(id: presetID)?.makeLayout() ?? LayoutTemplates.columns(count: 2)
        case .builder:
            return LayoutTemplates.make(kind, columns: columns, rows: rows, center: center)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text(L("Nowy układ", "New layout"))
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                Spacer()
                Picker("", selection: $mode) {
                    Text(L("Gotowe szablony", "Ready-made")).tag(Mode.presets)
                    Text(L("Kreator", "Builder")).tag(Mode.builder)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .frame(width: 260)
            }

            if mode == .presets {
                presetGallery
            } else {
                builder
            }

            HStack {
                Spacer()
                Button(L("Anuluj", "Cancel")) { dismiss() }
                    .buttonStyle(GlassButtonStyle())
                    .keyboardShortcut(.cancelAction)
                Button(L("Utwórz", "Create")) {
                    onCreate(generated)
                    dismiss()
                }
                .buttonStyle(GlassButtonStyle(prominent: true))
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 760)
    }

    // MARK: Ready-made layouts grouped by screen type

    private var presetGallery: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("", selection: $screenClass) {
                ForEach(ScreenClass.allCases) { screen in
                    Text(screen.shortTitle).tag(screen)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .onChange(of: screenClass) { _, screen in
                presetID = LayoutPresets.presets(for: screen).first?.id ?? ""
            }

            HStack(spacing: 6) {
                Text(screenClass.title).font(.system(size: 13, weight: .semibold, design: .rounded))
                Text("· " + screenClass.subtitle).font(.caption).foregroundStyle(.secondary)
                Spacer()
                if ScreenClass(aspect: Double(aspect)) == screenClass {
                    Label(L("Pasuje do tego ekranu", "Matches this screen"), systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(Color.green)
                }
            }

            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: screenClass == .standard ? 160 : 220), spacing: 10)], spacing: 10) {
                    ForEach(LayoutPresets.presets(for: screenClass)) { preset in
                        presetCard(preset)
                    }
                }
                .padding(2)
            }
            .frame(height: 330)
        }
    }

    private func presetCard(_ preset: LayoutPreset) -> some View {
        let selected = preset.id == presetID
        return Button {
            presetID = preset.id
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                LayoutThumbnail(zones: preset.makeLayout().zones, aspect: CGFloat(preset.screen.previewAspect), highlighted: selected)
                    .frame(height: 56)
                    .frame(maxWidth: .infinity)
                Text(preset.name).font(.system(size: 12, weight: .semibold, design: .rounded))
                Text(preset.hint).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                Text(preset.pixelSummary).font(.system(size: 10, design: .monospaced)).foregroundStyle(.tertiary)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(selected ? Color.accentColor.opacity(0.22) : Color.primary.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(selected ? Color.accentColor.opacity(0.7) : Color.clear, lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(preset.hint)
    }

    // MARK: Parametric builder

    private var builder: some View {
        VStack(alignment: .leading, spacing: 18) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 10)], spacing: 10) {
                ForEach(TemplateKind.allCases) { option in
                    Button {
                        kind = option
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: option.symbol).font(.system(size: 22, weight: .medium))
                            Text(option.title).font(.system(size: 12, weight: .semibold, design: .rounded))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(kind == option ? Color.accentColor.opacity(0.25) : Color.primary.opacity(0.06))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(kind == option ? Color.accentColor.opacity(0.7) : Color.clear, lineWidth: 1)
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }

            parameters
                .frame(minHeight: 28)

            LayoutThumbnail(zones: generated.zones, aspect: aspect, highlighted: true)
                .frame(height: 120)
                .frame(maxWidth: .infinity)
        }
        .frame(minHeight: 380, alignment: .top)
    }

    @ViewBuilder
    private var parameters: some View {
        switch kind {
        case .columns:
            Stepper(L("Kolumny: \(columns)", "Columns: \(columns)"), value: $columns, in: 1...10)
        case .rows:
            Stepper(L("Wiersze: \(rows)", "Rows: \(rows)"), value: $rows, in: 1...6)
        case .grid:
            HStack(spacing: 24) {
                Stepper(L("Kolumny: \(columns)", "Columns: \(columns)"), value: $columns, in: 1...10)
                Stepper(L("Wiersze: \(rows)", "Rows: \(rows)"), value: $rows, in: 1...6)
            }
        case .focus, .sides:
            HStack {
                Text(L("Szerokość środka: \(Int((center * 100).rounded()))%", "Centre width: \(Int((center * 100).rounded()))%"))
                    .frame(width: 190, alignment: .leading)
                Slider(value: $center, in: 0.25...0.8, step: 0.05)
            }
        case .canvas:
            Text(L("Zaczniesz od dwóch stref i dowolnie je przesuniesz, dodasz lub podzielisz.", "You start with two zones and can move, add or split them freely."))
                .foregroundStyle(.secondary)
        }
    }
}
