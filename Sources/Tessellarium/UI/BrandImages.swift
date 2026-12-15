import AppKit
import SwiftUI

/// Brand artwork drawn in code, so the app needs no image assets besides AppIcon.icns.
@MainActor
enum BrandImages {
    /// Menu bar icon: an isometric cube (one tile of a tumbling-blocks tessellation).
    /// A template image, so macOS tints it for light/dark menu bars.
    static let menuBarIcon: NSImage = makeCube(badge: false)

    /// The same cube with a dot in the corner: a new version is available.
    static let menuBarIconWithBadge: NSImage = makeCube(badge: true)

    private static func makeCube(badge: Bool) -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size, flipped: true) { rect in
            let c = CGPoint(x: rect.midX, y: rect.midY)
            let r: CGFloat = 8
            func vertex(_ degrees: CGFloat) -> CGPoint {
                let a = degrees * .pi / 180
                return CGPoint(x: c.x + r * cos(a), y: c.y + r * sin(a))
            }
            let top = vertex(-90), upRight = vertex(-30), lowRight = vertex(30)
            let bottom = vertex(90), lowLeft = vertex(150), upLeft = vertex(210)

            let topFace = NSBezierPath()
            topFace.move(to: c); topFace.line(to: upLeft); topFace.line(to: top); topFace.line(to: upRight); topFace.close()
            NSColor.black.setFill()
            topFace.fill()

            let outline = NSBezierPath()
            outline.move(to: top)
            for p in [upRight, lowRight, bottom, lowLeft, upLeft] { outline.line(to: p) }
            outline.close()
            outline.move(to: c); outline.line(to: bottom)
            outline.lineWidth = 1.6
            outline.lineJoinStyle = .round
            NSColor.black.setStroke()
            outline.stroke()

            if badge {
                // Punch a gap around the dot so it reads clearly against the cube.
                let gap = NSBezierPath(ovalIn: CGRect(x: rect.maxX - 8.5, y: rect.minY - 0.5, width: 9, height: 9))
                NSGraphicsContext.current?.compositingOperation = .clear
                gap.fill()
                NSGraphicsContext.current?.compositingOperation = .sourceOver
                NSBezierPath(ovalIn: CGRect(x: rect.maxX - 7, y: rect.minY + 1, width: 6, height: 6)).fill()
            }
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = badge ? L("Tessellarium – dostępna aktualizacja", "Tessellarium – update available") : "Tessellarium"
        return image
    }
}

/// The real app icon (from AppIcon.icns), with a gradient fallback when run outside the bundle.
struct AppIconView: View {
    var size: CGFloat = 38

    var body: some View {
        Image(nsImage: NSApp.applicationIconImage)
            .resizable()
            .interpolation(.high)
            .frame(width: size, height: size)
            .shadow(color: Theme.accentColors[1].opacity(0.35), radius: size * 0.12, x: 0, y: size * 0.06)
    }
}
