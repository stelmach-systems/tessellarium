import CoreGraphics

enum ZoneGeometry {
    /// Zone rectangles inside `bounds` (top-left origin), with `spacing` between zones and at the edges.
    static func rects(zones: [Zone], spacing: Double, in bounds: CGRect) -> [CGRect] {
        let s = CGFloat(max(0, spacing))
        let inner = bounds.insetBy(dx: s / 2, dy: s / 2)
        return zones.map { zone in
            let cell = CGRect(
                x: inner.minX + CGFloat(zone.x) * inner.width,
                y: inner.minY + CGFloat(zone.y) * inner.height,
                width: CGFloat(zone.w) * inner.width,
                height: CGFloat(zone.h) * inner.height
            )
            var r = cell.insetBy(dx: s / 2, dy: s / 2)
            // A zone thinner than the gap would become CGRect.null (infinite origin);
            // keep it as a 1 pt sliver in the middle of its cell instead.
            if r.isNull || !r.minX.isFinite || !r.minY.isFinite {
                r = CGRect(x: cell.midX, y: cell.midY, width: 1, height: 1)
            }
            return CGRect(x: r.minX.rounded(), y: r.minY.rounded(),
                          width: max(r.width.rounded(), 1), height: max(r.height.rounded(), 1))
        }
    }

    static func rects(for layout: ZoneLayout, in bounds: CGRect) -> [CGRect] {
        rects(zones: layout.zones, spacing: layout.spacing, in: bounds)
    }

    static func union(_ rects: [CGRect]) -> CGRect? {
        guard var result = rects.first else { return nil }
        for r in rects.dropFirst() { result = result.union(r) }
        return result
    }

    static func area(_ r: CGRect) -> CGFloat {
        r.isNull ? 0 : r.width * r.height
    }

    static func iou(_ a: CGRect, _ b: CGRect) -> CGFloat {
        let i = area(a.intersection(b))
        let u = area(a) + area(b) - i
        return u > 0 ? i / u : 0
    }

    static func distance(from p: CGPoint, to r: CGRect) -> CGFloat {
        let dx = max(r.minX - p.x, 0, p.x - r.maxX)
        let dy = max(r.minY - p.y, 0, p.y - r.maxY)
        return hypot(dx, dy)
    }

    /// Which zones a drag at `point` targets.
    /// With an anchor (span modifier held) every zone touched by the anchor→point rectangle is selected.
    /// In the gap between zones, the neighbours on both sides are selected (drop "between" = span both).
    static func selection(in rects: [CGRect], point p: CGPoint, anchor: CGPoint?, gapTolerance: CGFloat) -> [Int] {
        if let a = anchor {
            let box = CGRect(x: min(a.x, p.x), y: min(a.y, p.y), width: abs(a.x - p.x) + 1, height: abs(a.y - p.y) + 1)
            let hits = rects.indices.filter { rects[$0].intersects(box) }
            if !hits.isEmpty { return hits }
        }
        let containing = rects.indices.filter { rects[$0].contains(p) }
        if let smallest = containing.min(by: { area(rects[$0]) < area(rects[$1]) }) {
            return [smallest]
        }
        let near = rects.indices.filter { distance(from: p, to: rects[$0]) <= gapTolerance }
        if !near.isEmpty { return near }
        return []
    }

    /// Zone indices sorted left→right, then top→bottom. Used for arrow-key navigation.
    static func spatialOrder(_ rects: [CGRect]) -> [Int] {
        rects.indices.sorted { a, b in
            if abs(rects[a].minX - rects[b].minX) > 4 { return rects[a].minX < rects[b].minX }
            return rects[a].minY < rects[b].minY
        }
    }

    /// Positions (in `order`) of zones that the window frame mostly covers.
    static func coveredPositions(order: [Int], rects: [CGRect], frame: CGRect) -> [Int] {
        order.indices.filter { position in
            let zone = rects[order[position]]
            return area(zone.intersection(frame)) / max(area(zone), 1) > 0.7
        }
    }
}
