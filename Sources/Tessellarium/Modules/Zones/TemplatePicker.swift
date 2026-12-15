import SwiftUI

struct TemplatePicker: View {
    var aspect: CGFloat
    var onCreate: (ZoneLayout) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var kind: TemplateKind = .focus
    @State private var columns = 3
    @State private var rows = 2
    @State private var center = 0.5

    private var generated: ZoneLayout {
        LayoutTemplates.make(kind, columns: columns, rows: rows, center: center)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(L("Nowy układ", "New layout"))
                .font(.system(size: 22, weight: .bold, design: .rounded))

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
        .frame(width: 600)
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
