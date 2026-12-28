import AppKit
import ChromaCore
import SwiftUI

extension Appearance {
    var nativeAppearance: NSAppearance? {
        let name: NSAppearance.Name =
            isDark
            ? (isHigh ? .accessibilityHighContrastDarkAqua : .darkAqua)
            : (isHigh ? .accessibilityHighContrastAqua : .aqua)
        return NSAppearance(named: name)
    }

    static func contrastSamples(for modes: [Appearance] = allCases) -> ContrastSamples {
        var result: ContrastSamples = [:]
        for mode in modes {
            mode.nativeAppearance?.performAsCurrentDrawingAppearance {
                for token in Token.allCases {
                    guard let color = token.appKitColor?.usingColorSpace(.sRGB) else { continue }
                    result[mode, default: [:]][token] = ContrastPaint(
                        red: color.redComponent, green: color.greenComponent,
                        blue: color.blueComponent, alpha: color.alphaComponent)
                }
            }
        }
        return result
    }
}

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
            var resolved: NSColor?
            var backing: NSColor?
            mode.nativeAppearance?.performAsCurrentDrawingAppearance {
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
