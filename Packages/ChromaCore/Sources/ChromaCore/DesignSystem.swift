/// A deterministic system of appearance-specific colors. An assignment is an explicit
/// decision, even when the selected color matches the current automatic value.
public struct DesignSystem: Equatable, Sendable {
    public private(set) var foundations: BrandFoundations

    private struct Key: Hashable, Sendable {
        let token: Token
        let appearance: Appearance
    }

    private var overrides: [Key: TokenValue] = [:]

    public init(foundations: BrandFoundations) {
        self.foundations = foundations
    }

    public subscript(_ token: Token, _ appearance: Appearance) -> TokenValue {
        overrides[Key(token: token, appearance: appearance)] ?? automatic(token, appearance).value
    }

    public func isOverridden(_ token: Token, _ appearance: Appearance) -> Bool {
        overrides[Key(token: token, appearance: appearance)] != nil
    }

    public func supportsSystem(_ token: Token) -> Bool {
        automatic(token, .light).value == .system
    }

    /// Passing nil restores the dependency on upstream colors. A system assignment
    /// is only meaningful for tokens that have a native platform equivalent.
    public mutating func set(_ value: TokenValue?, for token: Token, in appearance: Appearance) {
        guard value != .system || supportsSystem(token) else { return }
        overrides[Key(token: token, appearance: appearance)] = value
    }

    public mutating func rebase(_ foundations: BrandFoundations) {
        self.foundations = foundations
    }

    /// System colors are approximations for drawing representative screens.
    /// Always use the subscript for export and contrast analysis.
    public func preview(_ token: Token, _ appearance: Appearance) -> RGB {
        if case .color(let color)? = overrides[Key(token: token, appearance: appearance)] { return color }
        return automatic(token, appearance).sample
    }

    /// The dependency order is foundations → brand → actions → labels.
    /// Read the resolved upstream value so a pinned color also drives its dependents.
    private func automatic(_ token: Token, _ appearance: Appearance) -> (value: TokenValue, sample: RGB) {
        let dark = appearance.isDark
        let high = appearance.isHigh
        func custom(_ color: RGB) -> (TokenValue, RGB) { (.color(color), color) }
        func system(_ sample: RGB) -> (TokenValue, RGB) { (.system, sample) }
        func gray(_ lightByte: UInt8, _ darkByte: UInt8) -> (TokenValue, RGB) {
            let value = dark ? darkByte : lightByte
            return system(RGB(red: value, green: value, blue: value))
        }
        func brand(_ family: BrandFamily) -> (TokenValue, RGB) {
            let source = foundations[family]
            guard appearance != .light else { return custom(source) }
            let base = OKLCH(source)
            // Keep highlights controlled in standard dark mode. Increased contrast
            // separates the fill from the surrounding platform surface.
            let target =
                dark
                ? (high ? max(base.lightness, 0.87) : min(max(base.lightness, 0.72), 0.89))
                : min(base.lightness, 0.41)
            return custom(base.lightness == target ? source : base.mappedToSRGB(at: target).linearRGB.encoded)
        }
        func status(_ red: UInt8, _ green: UInt8, _ blue: UInt8) -> (TokenValue, RGB) {
            let reference = OKLCH(RGB(red: red, green: green, blue: blue))
            let target = dark ? (high ? 0.9 : 0.8) : (high ? 0.37 : 0.48)
            return system(reference.mappedToSRGB(at: target).linearRGB.encoded)
        }

        switch token {
        case .brandPrimary: return brand(.primary)
        case .brandSecondary: return brand(.secondary)
        case .brandTertiary: return brand(.tertiary)
        case .brandAccent: return brand(.accent)
        case .brandComplementary: return brand(.complementary)

        case .actionPrimary: return custom(preview(.brandPrimary, appearance))
        case .actionSecondary: return custom(preview(.brandSecondary, appearance))
        case .actionOnPrimary: return custom(preview(.actionPrimary, appearance).contrastingInk)
        case .actionOnSecondary: return custom(preview(.actionSecondary, appearance).contrastingInk)
        case .actionTint:
            let source = OKLCH(preview(.brandPrimary, appearance))
            let target =
                dark
                ? max(source.lightness, high ? 0.9 : 0.76)
                : min(source.lightness, high ? 0.37 : 0.49)
            return custom(source.mappedToSRGB(at: target).linearRGB.encoded)
        case .borderSubtle, .borderStandard, .borderStrong:
            let lightness: Double
            if token == .borderStrong {
                lightness = dark ? (high ? 0.84 : 0.68) : (high ? 0.41 : 0.56)
            } else if token == .borderStandard {
                lightness = dark ? (high ? 0.65 : 0.46) : (high ? 0.55 : 0.74)
            } else {
                lightness = dark ? (high ? 0.54 : 0.35) : (high ? 0.64 : 0.86)
            }
            return custom(OKLCH(foundations[.neutral]).mappedToSRGB(at: lightness).linearRGB.encoded)
        case .textInverse: return custom(dark ? .black : .white)

        case .textPrimary: return gray(0, 255)
        case .textSecondary: return high ? gray(36, 224) : gray(80, 194)
        case .textTertiary: return high ? gray(62, 205) : gray(98, 175)
        case .textQuaternary: return high ? gray(93, 181) : gray(132, 148)
        case .textPlaceholder: return high ? gray(62, 205) : gray(102, 172)
        case .textDisabled, .actionDisabled: return high ? gray(99, 166) : gray(144, 122)

        case .backgroundPrimary, .surfacePrimary: return gray(255, 0)
        case .backgroundSecondary, .backgroundGrouped, .surfaceSecondary:
            return high ? gray(230, 34) : gray(242, 25)
        case .backgroundTertiary, .backgroundGroupedTertiary, .surfaceElevated:
            return high ? gray(214, 49) : gray(231, 45)
        case .backgroundGroupedSecondary, .surfaceCard, .surfaceContainer:
            return high ? gray(255, 25) : gray(255, 32)

        case .actionDestructive, .statusError: return status(230, 45, 45)
        case .statusWarning: return status(240, 161, 0)
        case .statusSuccess: return status(32, 156, 79)
        case .statusInformation, .borderFocus: return status(30, 115, 227)

        case .fillPrimary: return high ? gray(177, 101) : gray(214, 70)
        case .fillSecondary: return high ? gray(192, 88) : gray(222, 61)
        case .fillTertiary: return high ? gray(207, 75) : gray(230, 52)
        case .fillQuaternary: return high ? gray(222, 62) : gray(238, 43)
        case .separatorStandard: return high ? gray(134, 132) : gray(208, 68)
        case .separatorOpaque: return high ? gray(109, 159) : gray(180, 88)
        case .selectionBackground:
            return system(high ? RGB(red: 10, green: 53, blue: 113) : RGB(red: 28, green: 92, blue: 190))
        case .selectionForeground: return system(.white)
        }
    }
}
