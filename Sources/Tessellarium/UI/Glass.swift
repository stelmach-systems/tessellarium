import AppKit
import SwiftUI

/// Visual language: frosted glass panels, soft gradients, continuous corners (iOS-like).
enum Theme {
    static var accentColors: [Color] {
        [Color(red: 0.33, green: 0.58, blue: 1.0), Color(red: 0.60, green: 0.38, blue: 1.0)]
    }
    static var accent: LinearGradient {
        LinearGradient(colors: accentColors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    static var glassStroke: LinearGradient {
        LinearGradient(colors: [Color.white.opacity(0.55), Color.white.opacity(0.08)], startPoint: .top, endPoint: .bottom)
    }
    static let cardRadius: CGFloat = 18
}

/// NSVisualEffectView bridge. Behind-window blending blurs whatever is under the window.
struct VisualEffectView: NSViewRepresentable {
    var material: NSVisualEffectView.Material = .hudWindow
    var blending: NSVisualEffectView.BlendingMode = .behindWindow
    var cornerRadius: CGFloat = 0

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.state = .active
        configure(view)
        return view
    }

    func updateNSView(_ view: NSVisualEffectView, context: Context) {
        configure(view)
    }

    private func configure(_ view: NSVisualEffectView) {
        if view.material != material { view.material = material }
        if view.blendingMode != blending { view.blendingMode = blending }
        let mask = cornerRadius > 0 ? Self.roundedMask(radius: cornerRadius) : nil
        if view.maskImage !== mask { view.maskImage = mask }
    }

    @MainActor private static var maskCache: [CGFloat: NSImage] = [:]

    /// Masks are cached per radius so re-renders don't allocate new images.
    @MainActor static func roundedMask(radius: CGFloat) -> NSImage {
        if let cached = maskCache[radius] { return cached }
        let edge = radius * 2 + 1
        let image = NSImage(size: NSSize(width: edge, height: edge), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        image.resizingMode = .stretch
        maskCache[radius] = image
        return image
    }
}

/// Window background: frosted base with soft colour blobs.
struct AuroraBackground: View {
    var body: some View {
        ZStack {
            VisualEffectView(material: .underWindowBackground, blending: .behindWindow)
            Circle()
                .fill(Color(red: 0.30, green: 0.55, blue: 1.0).opacity(0.30))
                .frame(width: 520, height: 520)
                .blur(radius: 140)
                .offset(x: -320, y: -220)
            Circle()
                .fill(Color(red: 0.62, green: 0.35, blue: 1.0).opacity(0.26))
                .frame(width: 480, height: 480)
                .blur(radius: 140)
                .offset(x: 340, y: 220)
            Circle()
                .fill(Color(red: 0.25, green: 0.85, blue: 0.95).opacity(0.16))
                .frame(width: 360, height: 360)
                .blur(radius: 120)
                .offset(x: 160, y: -260)
        }
        .ignoresSafeArea()
    }
}

struct GlassCard: ViewModifier {
    var radius: CGFloat = Theme.cardRadius
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Theme.glassStroke, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.16), radius: 14, x: 0, y: 6)
    }
}

extension View {
    func glassCard(radius: CGFloat = Theme.cardRadius, padding: CGFloat = 16) -> some View {
        modifier(GlassCard(radius: radius, padding: padding))
    }
}

struct GlassButtonStyle: ButtonStyle {
    var prominent = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .foregroundStyle(prominent ? Color.white : Color.primary)
            .background {
                if prominent {
                    Capsule().fill(Theme.accent)
                } else {
                    Capsule().fill(.ultraThinMaterial)
                }
            }
            .overlay(Capsule().strokeBorder(Color.white.opacity(prominent ? 0.45 : 0.3), lineWidth: 0.8))
            .shadow(color: prominent ? Theme.accentColors[0].opacity(0.35) : Color.black.opacity(0.08), radius: 8, x: 0, y: 3)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
            .contentShape(Capsule())
    }
}

/// iOS-Settings-like rounded icon with a glossy highlight.
struct IconBadge: View {
    let symbol: String
    var colors: [Color] = Theme.accentColors
    var size: CGFloat = 30

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
        shape
            .fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay(shape.fill(LinearGradient(colors: [Color.white.opacity(0.45), Color.clear], startPoint: .top, endPoint: .center)))
            .overlay(
                Image(systemName: symbol)
                    .font(.system(size: size * 0.48, weight: .semibold))
                    .foregroundStyle(Color.white)
            )
            .frame(width: size, height: size)
            .shadow(color: (colors.last ?? .blue).opacity(0.35), radius: 6, x: 0, y: 3)
    }
}

struct KeyCap: View {
    let keys: String

    var body: some View {
        Text(KeyLabels.format(keys))
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(Color.white.opacity(0.3), lineWidth: 0.8))
    }
}

struct SectionTitle: View {
    let text: String

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 11, weight: .semibold, design: .rounded))
            .foregroundStyle(.secondary)
            .tracking(0.6)
    }
}

struct SettingRow<Control: View>: View {
    let title: String
    var subtitle: String? = nil
    @ViewBuilder var control: () -> Control

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 13, weight: .medium))
                if let subtitle {
                    Text(subtitle).font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 12)
            control()
        }
        .padding(.vertical, 4)
    }
}
