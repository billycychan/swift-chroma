import AppKit
import ChromaCore
import SwiftUI

/// A display sample, never an input to contrast calculations or export.
struct SummitPaint {
    let color: Color
    let rgb: RGB
    let opacity: Double
    let swatch: Color
    let ink: Color

    var value: String {
        opacity == 1 ? rgb.hex : "\(rgb.hex) · \(opacity.formatted(.percent))"
    }

    init(_ system: DesignSystem, _ token: Token, _ mode: Appearance, desktop: Bool) {
        if desktop, system[token, mode] == .system, let reference = token.appKitColor {
            let name: NSAppearance.Name =
                mode.isDark
                ? (mode.isHigh ? .accessibilityHighContrastDarkAqua : .darkAqua)
                : (mode.isHigh ? .accessibilityHighContrastAqua : .aqua)
            var resolved: NSColor?
            var backing: NSColor?
            NSAppearance(named: name)?.performAsCurrentDrawingAppearance {
                resolved = reference.usingColorSpace(.sRGB)
                backing = NSColor.windowBackgroundColor.usingColorSpace(.sRGB)
            }
            if let resolved, let sample = RGB(screenColor: resolved) {
                color = Color(nsColor: resolved)
                rgb = sample
                opacity = resolved.alphaComponent
                // A translucent reference needs a stable backing independent of the studio material.
                let chip =
                    backing?.blended(withFraction: opacity, of: resolved.withAlphaComponent(1))
                    ?? resolved.withAlphaComponent(1)
                swatch = Color(nsColor: chip)
                ink = (RGB(screenColor: chip) ?? sample).ink
                return
            }
        }
        rgb = system.preview(token, mode)
        color = rgb.display
        opacity = 1
        swatch = color
        ink = rgb.ink
    }
}
