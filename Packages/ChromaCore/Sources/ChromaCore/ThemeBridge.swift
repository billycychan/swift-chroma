extension ThemeRole {
    /// Mapping for the five-role editor, v2 snapshots and legacy snippet formats.
    public var token: Token {
        switch self {
        case .background: .backgroundPrimary
        case .surface: .surfaceCard
        case .primaryText: .textPrimary
        case .accent: .actionPrimary
        case .onAccent: .actionOnPrimary
        }
    }
}

extension DesignSystem {
    public init(palette: Palette, legacy: InterfaceTheme? = nil) {
        self.init(foundations: BrandFoundations(palette: palette))
        if let legacy {
            for role in ThemeRole.allCases {
                for dark in [false, true] {
                    set(.color(legacy[role, dark: dark]), for: role.token, in: dark ? .dark : .light)
                }
            }
        }
    }

    /// A flat sample for the original opaque-pair lab and snippet exports.
    /// Never use these approximations as measurements of dynamic system colors.
    public var sampleTheme: InterfaceTheme {
        var sample = InterfaceTheme(palette: foundations.palette)
        for role in ThemeRole.allCases {
            for dark in [false, true] {
                sample[role, dark: dark] = preview(role.token, dark ? .dark : .light)
            }
        }
        return sample
    }

    public func rebased(on palette: Palette) -> Self {
        var copy = self
        copy.rebase(BrandFoundations(palette: palette))
        return copy
    }
}
