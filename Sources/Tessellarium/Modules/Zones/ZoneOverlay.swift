import AppKit
import SwiftUI

@MainActor
final class OverlayModel: ObservableObject {
    @Published var zones: [CGRect] = []
    @Published var highlighted: Set<Int> = []
    @Published var showNumbers = true
}

/// Transparent, click-through panel that draws the zones of one screen while dragging.
@MainActor
final class ZoneOverlayController {
    private var panel: NSPanel?
    private let model = OverlayModel()
    /// Number of model changes that required a redraw (for the benchmark).
    private(set) var renderCount = 0
    private var lastLayout: ZoneLayout?
    private var lastSize: CGSize = .zero
    /// Benchmarks and soak runs draw the overlay fully transparent, so they
    /// measure the real rendering cost without flashing zones on the user's screen.
    static var invisibleForTesting = false

    func show(on screen: NSScreen, layout: ZoneLayout, highlighted: Set<Int>, showNumbers: Bool) {
        let frame = screen.visibleFrame
        let panel = ensurePanel(frame: frame)
        if panel.frame != frame {
            panel.setFrame(frame, display: false)
        }
        var changed = false
        if lastLayout != layout || lastSize != frame.size {
            lastLayout = layout
            lastSize = frame.size
            let rects = ZoneGeometry.rects(for: layout, in: CGRect(origin: .zero, size: frame.size))
            if model.zones != rects { model.zones = rects; changed = true }
        }
        if model.highlighted != highlighted { model.highlighted = highlighted; changed = true }
        if model.showNumbers != showNumbers { model.showNumbers = showNumbers; changed = true }
        if changed { renderCount += 1 }

        if Self.invisibleForTesting {
            panel.alphaValue = 0
            if !panel.isVisible { panel.orderFrontRegardless() }
            return
        }
        if !panel.isVisible {
            panel.alphaValue = 0
            panel.orderFrontRegardless()
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.12
                panel.animator().alphaValue = 1
            }
        }
    }

    /// Forces SwiftUI to apply pending changes and draw now (benchmark only).
    func flushForBenchmark() {
        guard let panel else { return }
        RunLoop.main.run(mode: .default, before: Date())
        panel.contentView?.layoutSubtreeIfNeeded()
        panel.displayIfNeeded()
        CATransaction.flush()
    }

    func hide() {
        guard let panel, panel.isVisible else { return }
        panel.orderOut(nil)
        model.highlighted = []
    }

    private func ensurePanel(frame: CGRect) -> NSPanel {
        if let panel { return panel }
        let panel = NSPanel(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.isReleasedWhenClosed = false
        panel.contentView = NSHostingView(rootView: ZoneOverlayView(model: model))
        self.panel = panel
        return panel
    }
}

struct ZoneOverlayView: View {
    @ObservedObject var model: OverlayModel

    var body: some View {
        ZStack {
            Color.black.opacity(0.10)
            ForEach(Array(model.zones.enumerated()), id: \.offset) { index, rect in
                OverlayZoneTile(
                    number: index + 1,
                    highlighted: model.highlighted.contains(index),
                    showNumber: model.showNumbers,
                    size: rect.size
                )
                .frame(width: rect.width, height: rect.height)
                .position(x: rect.midX, y: rect.midY)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
    }
}

struct OverlayZoneTile: View {
    let number: Int
    let highlighted: Bool
    let showNumber: Bool
    let size: CGSize

    var body: some View {
        let radius: CGFloat = 18
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        ZStack {
            VisualEffectView(material: .hudWindow, blending: .behindWindow, cornerRadius: radius)
            shape.fill(Theme.accent).opacity(highlighted ? 0.55 : 0.0)
            shape.fill(Color.white.opacity(highlighted ? 0.06 : 0.10))
            // Glossy top sheen.
            shape.fill(LinearGradient(colors: [Color.white.opacity(0.22), Color.clear], startPoint: .top, endPoint: .center))
            shape.strokeBorder(
                LinearGradient(colors: [Color.white.opacity(highlighted ? 0.95 : 0.55), Color.white.opacity(0.12)],
                               startPoint: .top, endPoint: .bottom),
                lineWidth: highlighted ? 2.5 : 1.2
            )
            if showNumber {
                Text("\(number)")
                    .font(.system(size: max(28, min(size.width, size.height) * 0.22), weight: .bold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(highlighted ? 0.95 : 0.6))
                    .shadow(color: Color.black.opacity(0.3), radius: 6, x: 0, y: 2)
            }
        }
        .scaleEffect(highlighted ? 1.0 : 0.985)
        .animation(.spring(response: 0.22, dampingFraction: 0.8), value: highlighted)
    }
}
