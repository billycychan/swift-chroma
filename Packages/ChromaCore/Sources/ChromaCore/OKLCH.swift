import Foundation

/// D65 OKLab using Ottosson's 2021 matrices (https://bottosson.github.io/posts/oklab/).
struct OKLab {
    let lightness: Double
    let a: Double
    let b: Double

    init(_ rgb: LinearSRGB) {
        let l = cbrt(0.4122214708 * rgb.red + 0.5363325363 * rgb.green + 0.0514459929 * rgb.blue)
        let m = cbrt(0.2119034982 * rgb.red + 0.6806995451 * rgb.green + 0.1073969566 * rgb.blue)
        let s = cbrt(0.0883024619 * rgb.red + 0.2817188376 * rgb.green + 0.6299787005 * rgb.blue)

        lightness = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s
        a = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
        b = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
    }

    init(_ color: OKLCH) {
        let radians = (color.hue ?? 0) * .pi / 180
        lightness = color.lightness
        a = color.chroma * cos(radians)
        b = color.chroma * sin(radians)
    }
}

/// Perceptual lightness in 0...1, absolute chroma and hue in degrees. Neutrals have no hue.
public struct OKLCH: Equatable, Sendable {
    public let lightness: Double
    public let chroma: Double
    public let hue: Double?

    // CSS Color 4's powerless hue threshold for converted OKLCH colors.
    private static let neutralThreshold = 0.000004

    public init?(lightness: Double, chroma: Double, hue: Double?) {
        guard (0...1).contains(lightness), chroma.isFinite, chroma >= 0,
            hue?.isFinite != false, hue != nil || chroma <= Self.neutralThreshold
        else { return nil }
        self.init(validLightness: lightness, chroma: chroma, hue: hue.map(wrappedDegrees))
    }

    private init(validLightness: Double, chroma: Double, hue: Double?) {
        lightness = validLightness
        self.chroma = chroma <= Self.neutralThreshold ? 0 : chroma
        self.hue = self.chroma == 0 ? nil : hue
    }

    public init(_ color: RGB) {
        let linear = LinearSRGB(color)
        if color.red == color.green && color.green == color.blue {
            // On the neutral axis L is exactly the cube root of linear intensity.
            self.init(validLightness: cbrt(linear.red), chroma: 0, hue: nil)
            return
        }
        let lab = OKLab(linear)
        self.init(
            validLightness: lab.lightness, chroma: hypot(lab.a, lab.b),
            hue: wrappedDegrees(atan2(lab.b, lab.a) * 180 / .pi))
    }

    var linearRGB: LinearSRGB { LinearSRGB(OKLab(self)) }

    /// Strict conversion. Out-of-gamut colors have no direct sRGB representation.
    public var rgb: RGB? {
        let linear = linearRGB
        return linear.isInGamut ? linear.encoded : nil
    }
}

extension OKLCH {
    /// Make a scale stop at a new lightness. Search from neutral toward the source
    /// chroma, retaining the last representable color rather than clipping channels.
    func mappedToSRGB(at target: Double) -> OKLCH {
        precondition((0...1).contains(target))
        func candidate(_ c: Double) -> OKLCH {
            OKLCH(validLightness: target, chroma: c, hue: hue)
        }

        if target == 0 || target == 1 { return candidate(0) }
        let requested = candidate(chroma)
        if requested.linearRGB.isInGamut { return requested }

        var best = candidate(0)
        var lower = 0.0
        var upper = chroma
        for _ in 0..<24 {
            if upper - lower <= 1e-6 { break }
            let mid = lower + (upper - lower) / 2
            let trial = candidate(mid)
            if trial.linearRGB.isInGamut {
                lower = mid
                best = trial
            } else {
                upper = mid
            }
        }
        return best
    }
}
