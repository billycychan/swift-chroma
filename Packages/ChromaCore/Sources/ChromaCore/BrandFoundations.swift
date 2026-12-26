/// Stable family identities independent of a swatch's display index.
public enum BrandFamily: String, CaseIterable, Codable, Sendable {
    case primary, secondary, tertiary, accent, complementary, neutral
}

public enum CreativeDirection: String, CaseIterable, Codable, Sendable {
    case essential, expressive, tonal
}

public struct BrandFoundations: Equatable, Sendable {
    public let palette: Palette

    public init(palette: Palette) {
        self.palette = palette
    }

    public init(primary: RGB, direction: CreativeDirection = .essential, harmony: Harmony? = nil) {
        let base = OKLCH(primary)
        func companion(_ rotation: Double, _ lightness: Double, _ saturation: Double) -> RGB {
            let hue = base.hue.map { $0 + rotation }
            let tone = OKLCH(lightness: lightness, chroma: base.chroma * saturation, hue: hue) ?? base
            return tone.mappedToSRGB(at: lightness).linearRGB.encoded
        }
        let dark = base.lightness < 0.55
        let angles: [Double]
        switch harmony {
        case .monochromatic: angles = [0, 0, 0, 0]
        case .analogous: angles = [24, -24, 48, -48]
        case .complementary: angles = [0, 180, 180, 0]
        case .triadic: angles = [120, -120, 120, -120]
        case nil: angles = [32, -32, 145, 180]
        }
        let colors: [RGB]
        switch direction {
        case .essential:
            colors = [
                primary, companion(angles[0], dark ? 0.65 : 0.43, 0.8),
                companion(angles[1], dark ? 0.82 : 0.74, 0.6),
                companion(angles[2], dark ? 0.74 : 0.54, 1.2),
                companion(angles[3], dark ? 0.52 : 0.66, 1),
            ]
        case .expressive:
            colors = [
                primary, companion(harmony == nil ? 67 : angles[0], dark ? 0.72 : 0.38, 1.35),
                companion(harmony == nil ? -73 : angles[1], 0.88, 0.95),
                companion(angles[2], dark ? 0.84 : 0.6, 1.65),
                companion(angles[3], dark ? 0.41 : 0.71, 1.35),
            ]
        case .tonal:
            colors = [
                primary, companion(angles[0], dark ? 0.57 : 0.35, 0.38),
                companion(angles[1], 0.92, 0.19),
                companion(angles[2], dark ? 0.75 : 0.48, 0.52),
                companion(angles[3], 0.64, 0.32),
            ]
        }
        guard let palette = Palette(colors: colors) else { preconditionFailure("Five brand colors required") }
        self.palette = palette
    }

    public subscript(_ family: BrandFamily) -> RGB {
        switch family {
        case .primary: return palette.colors[0]
        case .secondary: return palette.colors[1]
        case .tertiary: return palette.colors[2]
        case .accent: return palette.colors[3]
        case .complementary: return palette.colors[4]
        case .neutral:
            let base = OKLCH(palette.colors[0])
            let neutral = OKLCH(lightness: 0.56, chroma: min(base.chroma * 0.1, 0.018), hue: base.hue)
            return neutral?.mappedToSRGB(at: 0.56).linearRGB.encoded ?? RGB(red: 116, green: 116, blue: 116)
        }
    }

    public func scale(_ family: BrandFamily) -> TonalScale { TonalScale(self[family]) }
}
