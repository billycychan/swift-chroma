/// Stable family identities independent of a swatch's display index.
public enum BrandFamily: String, CaseIterable, Codable, Sendable {
    case primary, secondary, tertiary, accent, complementary, neutral
}

public struct BrandFoundations: Equatable, Sendable {
    public let palette: Palette

    public init(palette: Palette) {
        self.palette = palette
    }

    public init(primary: RGB) {
        let base = OKLCH(primary)
        func companion(_ rotation: Double, _ lightness: Double, _ saturation: Double) -> RGB {
            let hue = base.hue.map { $0 + rotation }
            let tone = OKLCH(lightness: lightness, chroma: base.chroma * saturation, hue: hue) ?? base
            return tone.mappedToSRGB(at: lightness).linearRGB.encoded
        }
        let dark = base.lightness < 0.55
        let colors = [
            primary, companion(32, dark ? 0.65 : 0.43, 0.8),
            companion(-32, dark ? 0.82 : 0.74, 0.6),
            companion(145, dark ? 0.74 : 0.54, 1.2),
            companion(180, dark ? 0.52 : 0.66, 1),
        ]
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
