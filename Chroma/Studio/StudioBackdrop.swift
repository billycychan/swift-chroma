import AppKit
import SwiftUI

struct StudioBackdrop: View {
    private var style = StudioAppearance()

    var body: some View {
        let material = style.effectiveMaterial
        ZStack {
            if material == .solid {
                Color(nsColor: .windowBackgroundColor)
            } else {
                if material != .clear {
                    DesktopBlur(material: material == .frosted ? .underWindowBackground : .sidebar)
                }
                Color(nsColor: .windowBackgroundColor).opacity(1 - style.visibility)
                (style.lighting < 0 ? Color.black : .white).opacity(abs(style.lighting) * 0.65)
            }
        }
        .ignoresSafeArea().allowsHitTesting(false).accessibilityHidden(true)
    }

    /// AppKit composites the desktop without Chroma reading wallpaper or window pixels.
    private struct DesktopBlur: NSViewRepresentable {
        let material: NSVisualEffectView.Material

        func makeNSView(context: Context) -> NSVisualEffectView {
            let effect = NSVisualEffectView()
            effect.blendingMode = .behindWindow
            effect.state = .active
            return effect
        }

        func updateNSView(_ view: NSVisualEffectView, context: Context) {
            view.material = material
        }
    }
}

struct StudioPanel: View {
    private var style = StudioAppearance()
    var radius: CGFloat = 0

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius)
        switch style.effectiveMaterial {
        case .solid: shape.fill(.background)
        case .frosted: shape.fill(.regularMaterial)
        case .glass, .clear:
            // Keep the glass behind the content so swatches keep their real colors.
            shape.fill(.background.opacity(style.effectiveMaterial == .clear ? 0.68 : 0.28))
                .glassEffect(style.effectiveMaterial == .clear ? .clear : .regular, in: shape)
        }
    }
}
