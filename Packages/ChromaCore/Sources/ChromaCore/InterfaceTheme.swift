/// Stable names shared by the preview and the exported iOS color assets.
public enum ThemeRole: String, CaseIterable, Sendable {
    case background, surface, primaryText, accent, onAccent
}

/// An editable pair of light and dark appearances derived from one five-color palette.
public struct InterfaceTheme: Equatable, Sendable {
    private var day: Appearance
    private var night: Appearance

    public init(palette: Palette) {
        day = Appearance(palette, dark: false)
        night = Appearance(palette, dark: true)
    }

    /// Each edit affects only the specified role and appearance, even for a low-contrast choice.
    public subscript(_ role: ThemeRole, dark dark: Bool) -> RGB {
        get { (dark ? night : day)[keyPath: Self.path(for: role)] }
        set {
            if dark {
                night[keyPath: Self.path(for: role)] = newValue
            } else {
                day[keyPath: Self.path(for: role)] = newValue
            }
        }
    }

    private static func path(for role: ThemeRole) -> WritableKeyPath<Appearance, RGB> {
        switch role {
        case .background: \.background
        case .surface: \.surface
        case .primaryText: \.primaryText
        case .accent: \.accent
        case .onAccent: \.onAccent
        }
    }

    private struct Appearance: Equatable, Sendable {
        var background: RGB
        var surface: RGB
        var primaryText: RGB
        var accent: RGB
        var onAccent: RGB

        init(_ palette: Palette, dark: Bool) {
            let colors = palette.colors
            // Bound the channel ranges so even an all-white or all-black palette has elevation.
            if dark {
                background = colors[0].tinting(gray: 14, amount: 0.06)
                surface = colors[2].tinting(gray: 36, amount: 0.08)
                primaryText = colors[3].tinting(gray: 255, amount: 0.12)
            } else {
                background = colors[2].tinting(gray: 243, amount: 0.05)
                surface = colors[4].tinting(gray: 255, amount: 0.015)
                primaryText = colors[0].tinting(gray: 20, amount: 0.22)
            }

            // Preserve the original accent when it works. Otherwise move its OKLCH
            // lightness, retaining its hue and as much chroma as sRGB permits.
            let source = colors[1]
            if source.contrastRatio(with: surface) >= 4.5 && source.contrastRatio(with: background) >= 3 {
                accent = source
            } else {
                accent = OKLCH(source).mappedToSRGB(at: dark ? 0.78 : 0.50).linearRGB.encoded
            }
            onAccent = accent.contrastingInk
        }
    }
}

extension RGB {
    fileprivate func tinting(gray: Double, amount: Double) -> RGB {
        func tint(_ byte: UInt8) -> UInt8 {
            UInt8((gray + (Double(byte) - gray) * amount).rounded())
        }
        return RGB(red: tint(red), green: tint(green), blue: tint(blue))
    }
}

extension InterfaceTheme {
    /// Keep explicit color choices while the unmodified roles follow swatch edits and moves.
    public func adapted(from previous: Palette, to palette: Palette) -> Self {
        let defaults = Self(palette: previous)
        var updated = Self(palette: palette)
        for dark in [false, true] {
            for role in ThemeRole.allCases where self[role, dark: dark] != defaults[role, dark: dark] {
                updated[role, dark: dark] = self[role, dark: dark]
            }
        }
        return updated
    }
}

extension InterfaceTheme {
    /// WCAG ratio for a text pairing, using the weaker pairing when text spans two surfaces.
    public func textContrast(_ role: ThemeRole, dark: Bool) -> Double {
        let color = self[role, dark: dark]
        switch role {
        case .primaryText:
            return min(
                color.contrastRatio(with: self[.background, dark: dark]),
                color.contrastRatio(with: self[.surface, dark: dark]))
        case .background, .surface: return color.contrastRatio(with: self[.primaryText, dark: dark])
        case .onAccent: return color.contrastRatio(with: self[.accent, dark: dark])
        case .accent: return color.contrastRatio(with: self[.onAccent, dark: dark])
        }
    }

    /// Find the nearest AA text color along the original OKLCH lightness axis.
    /// Return nil for non-text roles, passing text or incompatible backgrounds.
    public func suggestedInk(for role: ThemeRole, dark: Bool) -> RGB? {
        guard role == .primaryText || role == .onAccent, textContrast(role, dark: dark) < 4.5 else {
            return nil
        }
        let source = OKLCH(self[role, dark: dark])
        let surfaces =
            role == .primaryText
            ? [self[.background, dark: dark], self[.surface, dark: dark]]
            : [self[.accent, dark: dark]]
        var best: RGB?
        var distance = Double.infinity

        // Check each surface's darker and lighter AA boundaries independently. The
        // intersection can be a narrow middle band where both black and white fail.
        for surface in surfaces {
            let luminance = surface.relativeLuminance
            for endpoint in [0.0, 1.0] {
                var candidate: RGB = endpoint == 0 ? .black : .white
                guard TextContrast(candidate, on: surface).normalAA else { continue }
                var passing = endpoint
                var failing = 1 - endpoint
                for _ in 0..<16 {
                    let mid = (passing + failing) / 2
                    let color = source.mappedToSRGB(at: mid).linearRGB.encoded
                    let lighter = color.relativeLuminance > luminance
                    if lighter == (endpoint == 1) && TextContrast(color, on: surface).normalAA {
                        candidate = color
                        passing = mid
                    } else {
                        failing = mid
                    }
                }
                let delta = abs(OKLCH(candidate).lightness - source.lightness)
                if delta < distance && surfaces.allSatisfy({ TextContrast(candidate, on: $0).normalAA }) {
                    best = candidate
                    distance = delta
                }
            }
        }
        return best
    }
}
