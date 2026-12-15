import SwiftUI

/// Interactive editor surface: drag zones to move, drag corners to resize.
/// Edges snap to the screen edges and to other zones' edges.
struct ZoneCanvas: View {
    @Binding var layout: ZoneLayout
    @Binding var selection: UUID?
    var aspect: CGFloat

    @State private var dragStart: Zone?

    private enum Corner: CaseIterable {
        case topLeft, topRight, bottomLeft, bottomRight

        var alignment: Alignment {
            switch self {
            case .topLeft: return .topLeading
            case .topRight: return .topTrailing
            case .bottomLeft: return .bottomLeading
            case .bottomRight: return .bottomTrailing
            }
        }

        var isLeft: Bool { self == .topLeft || self == .bottomLeft }
        var isTop: Bool { self == .topLeft || self == .topRight }
    }

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.black.opacity(0.28))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.18), lineWidth: 1)
                    )
                    .contentShape(Rectangle())
                    .onTapGesture { selection = nil }

                GridLines(columns: 12, rows: 6)
                    .stroke(Color.white.opacity(0.05), lineWidth: 1)
                    .allowsHitTesting(false)

                ForEach(Array(layout.zones.enumerated()), id: \.element.id) { index, zone in
                    zoneView(index: index, zone: zone, size: size)
                }
            }
            .coordinateSpace(name: "canvas")
        }
        .aspectRatio(aspect, contentMode: .fit)
        .shadow(color: Color.black.opacity(0.25), radius: 20, x: 0, y: 10)
    }

    private func zoneView(index: Int, zone: Zone, size: CGSize) -> some View {
        let rect = CGRect(
            x: CGFloat(zone.x) * size.width,
            y: CGFloat(zone.y) * size.height,
            width: CGFloat(zone.w) * size.width,
            height: CGFloat(zone.h) * size.height
        ).insetBy(dx: 3, dy: 3)
        let selected = selection == zone.id
        return EditableZoneTile(number: index + 1, zone: zone, selected: selected)
            .frame(width: max(rect.width, 4), height: max(rect.height, 4))
            .contentShape(Rectangle())
            .onTapGesture { selection = zone.id }
            .gesture(moveGesture(id: zone.id, size: size))
            .overlay {
                if selected {
                    ZStack {
                        ForEach(Corner.allCases, id: \.self) { corner in
                            HandleDot()
                                .gesture(resizeGesture(id: zone.id, corner: corner, size: size))
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: corner.alignment)
                        }
                    }
                }
            }
            .position(x: rect.midX, y: rect.midY)
    }

    // MARK: Gestures

    private func moveGesture(id: UUID, size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 3, coordinateSpace: .named("canvas"))
            .onChanged { value in
                guard let index = layout.zones.firstIndex(where: { $0.id == id }) else { return }
                if dragStart == nil {
                    dragStart = layout.zones[index]
                    selection = id
                }
                guard let start = dragStart, size.width > 0, size.height > 0 else { return }
                let dx = Double(value.translation.width / size.width)
                let dy = Double(value.translation.height / size.height)
                var zone = layout.zones[index]
                zone.x = Snapper.snapPosition(start.x + dx, length: start.w, candidates: xEdges(excluding: id))
                zone.y = Snapper.snapPosition(start.y + dy, length: start.h, candidates: yEdges(excluding: id))
                layout.zones[index] = zone
            }
            .onEnded { _ in
                dragStart = nil
                layout.kind = .canvas
            }
    }

    private func resizeGesture(id: UUID, corner: Corner, size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 1, coordinateSpace: .named("canvas"))
            .onChanged { value in
                guard let index = layout.zones.firstIndex(where: { $0.id == id }) else { return }
                if dragStart == nil { dragStart = layout.zones[index] }
                guard let start = dragStart, size.width > 0, size.height > 0 else { return }
                let dx = Double(value.translation.width / size.width)
                let dy = Double(value.translation.height / size.height)
                let minSize = 0.03
                let xs = xEdges(excluding: id)
                let ys = yEdges(excluding: id)

                var minX = start.x
                var maxX = start.x + start.w
                var minY = start.y
                var maxY = start.y + start.h

                if corner.isLeft {
                    minX = min(max(Snapper.snap(start.x + dx, to: xs), 0), maxX - minSize)
                } else {
                    maxX = max(min(Snapper.snap(start.x + start.w + dx, to: xs), 1), minX + minSize)
                }
                if corner.isTop {
                    minY = min(max(Snapper.snap(start.y + dy, to: ys), 0), maxY - minSize)
                } else {
                    maxY = max(min(Snapper.snap(start.y + start.h + dy, to: ys), 1), minY + minSize)
                }

                var zone = layout.zones[index]
                zone.x = minX
                zone.y = minY
                zone.w = maxX - minX
                zone.h = maxY - minY
                layout.zones[index] = zone
            }
            .onEnded { _ in
                dragStart = nil
                layout.kind = .canvas
            }
    }

    private func xEdges(excluding id: UUID) -> [Double] {
        [0, 1] + layout.zones.filter { $0.id != id }.flatMap { [$0.x, $0.x + $0.w] }
    }

    private func yEdges(excluding id: UUID) -> [Double] {
        [0, 1] + layout.zones.filter { $0.id != id }.flatMap { [$0.y, $0.y + $0.h] }
    }
}

enum Snapper {
    static let threshold = 0.012
    static let grid = 0.005

    static func snap(_ value: Double, to candidates: [Double]) -> Double {
        if let nearest = candidates.min(by: { abs($0 - value) < abs($1 - value) }), abs(nearest - value) < threshold {
            return nearest
        }
        return (value / grid).rounded() * grid
    }

    /// Snaps a moving zone by its leading edge, else its trailing edge, else to the grid.
    static func snapPosition(_ origin: Double, length: Double, candidates: [Double]) -> Double {
        let upper = max(0, 1 - length)
        let clamped = min(max(origin, 0), upper)
        if let nearest = candidates.min(by: { abs($0 - clamped) < abs($1 - clamped) }), abs(nearest - clamped) < threshold {
            return min(max(nearest, 0), upper)
        }
        let end = clamped + length
        if let nearest = candidates.min(by: { abs($0 - end) < abs($1 - end) }), abs(nearest - end) < threshold {
            return min(max(nearest - length, 0), upper)
        }
        return min(max((clamped / grid).rounded() * grid, 0), upper)
    }
}

struct GridLines: Shape {
    let columns: Int
    let rows: Int

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for c in 1..<columns {
            let x = rect.minX + rect.width * CGFloat(c) / CGFloat(columns)
            path.move(to: CGPoint(x: x, y: rect.minY))
            path.addLine(to: CGPoint(x: x, y: rect.maxY))
        }
        for r in 1..<rows {
            let y = rect.minY + rect.height * CGFloat(r) / CGFloat(rows)
            path.move(to: CGPoint(x: rect.minX, y: y))
            path.addLine(to: CGPoint(x: rect.maxX, y: y))
        }
        return path
    }
}

struct HandleDot: View {
    var body: some View {
        Circle()
            .fill(Color.white)
            .overlay(Circle().strokeBorder(Theme.accent, lineWidth: 2))
            .frame(width: 14, height: 14)
            .shadow(color: Color.black.opacity(0.35), radius: 4, x: 0, y: 1)
            .frame(width: 24, height: 24)
            .contentShape(Circle())
    }
}

struct EditableZoneTile: View {
    let number: Int
    let zone: Zone
    let selected: Bool

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        ZStack {
            shape.fill(.ultraThinMaterial)
            shape.fill(Theme.accent).opacity(selected ? 0.6 : 0.22)
            shape.fill(LinearGradient(colors: [Color.white.opacity(0.22), Color.clear], startPoint: .top, endPoint: .center))
            shape.strokeBorder(
                LinearGradient(colors: [Color.white.opacity(selected ? 0.95 : 0.5), Color.white.opacity(0.1)],
                               startPoint: .top, endPoint: .bottom),
                lineWidth: selected ? 2 : 1
            )
            VStack(spacing: 2) {
                Text("\(number)")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.white)
                Text("\(Int((zone.w * 100).rounded()))% × \(Int((zone.h * 100).rounded()))%")
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.75))
            }
            .minimumScaleFactor(0.4)
            .padding(4)
        }
        .shadow(color: Color.black.opacity(selected ? 0.35 : 0.15), radius: selected ? 14 : 6, x: 0, y: 4)
    }
}
