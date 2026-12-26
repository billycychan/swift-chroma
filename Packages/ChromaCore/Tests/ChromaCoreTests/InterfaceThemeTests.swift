import ChromaCore
import Testing

@Test
func suggestedThemeUsesPaletteAndDistinctAppearances() {
    let theme = InterfaceTheme(palette: .sample)
    #expect(theme == InterfaceTheme(palette: .sample))
    #expect(theme[.accent, dark: false] == Palette.sample.colors[1])
    #expect(theme[.accent, dark: true] != theme[.accent, dark: false])
    #expect(
        theme[.background, dark: true].relativeLuminance < theme[.background, dark: false].relativeLuminance)
}

@Test(arguments: ["000000", "FFFFFF", "FF0000", "00FF00", "0000FF", "FFFF00", "00FFFF", "FF00FF", "777777"])
func monochromePalettesStillProduceReadableThemes(hex: String) throws {
    let source = try #require(RGB(hex: hex))
    let palette = try #require(Palette(colors: Array(repeating: source, count: 5)))
    let theme = InterfaceTheme(palette: palette)
    for dark in [false, true] {
        let background = theme[.background, dark: dark]
        let surface = theme[.surface, dark: dark]
        let text = theme[.primaryText, dark: dark]
        let accent = theme[.accent, dark: dark]
        let label = theme[.onAccent, dark: dark]
        #expect(surface.relativeLuminance > background.relativeLuminance)
        #expect(TextContrast(text, on: surface).normalAA)
        #expect(TextContrast(text, on: background).normalAA)
        #expect(TextContrast(label, on: accent).normalAA)
        #expect(label == accent.contrastingInk)
        #expect(accent.contrastRatio(with: surface) >= 3)
        #expect(accent.contrastRatio(with: background) >= 3)
    }
}

@Test
func themeEditsAreIsolatedAcrossRolesAndAppearances() {
    let original = InterfaceTheme(palette: .sample)
    for dark in [false, true] {
        for target in ThemeRole.allCases {
            var edited = original
            let replacement = original[target, dark: dark] == .black ? RGB.white : .black
            edited[target, dark: dark] = replacement
            for role in ThemeRole.allCases {
                let expected = role == target ? replacement : original[role, dark: dark]
                #expect(edited[role, dark: dark] == expected)
                #expect(edited[role, dark: !dark] == original[role, dark: !dark])
            }
        }
    }
}

@Test
func inkSuggestionsRespectBothSurfacesAndFinalBytes() throws {
    var theme = InterfaceTheme(palette: .sample)
    theme[.background, dark: false] = .white
    theme[.surface, dark: false] = .black
    theme[.primaryText, dark: false] = .white
    #expect(theme.textContrast(.background, dark: false) == 1)
    #expect(theme.textContrast(.surface, dark: false) > 20)
    #expect(theme.textContrast(.primaryText, dark: false) == 1)
    let ink = try #require(theme.suggestedInk(for: .primaryText, dark: false))
    // The lightest gray that clears 4.5:1 against white also clears it against black.
    #expect(ink.hex == "#767676")
    theme[.primaryText, dark: false] = ink
    #expect(theme.textContrast(.primaryText, dark: false) >= 4.5)
    #expect(theme.suggestedInk(for: .primaryText, dark: false) == nil)
}

@Test
func incompatibleSurfacesDoNotOfferAnUnsafeFix() throws {
    var theme = InterfaceTheme(palette: .sample)
    theme[.background, dark: false] = try #require(RGB(hex: "666666"))
    theme[.surface, dark: false] = try #require(RGB(hex: "888888"))
    #expect(theme.textContrast(.primaryText, dark: false) < 4.5)
    #expect(theme.suggestedInk(for: .primaryText, dark: false) == nil)
    #expect(theme.suggestedInk(for: .surface, dark: false) == nil)
}

@Test
func accentInkSuggestionKeepsAChromaticHue() throws {
    var theme = InterfaceTheme(palette: .sample)
    let source = try #require(RGB(hex: "155080"))
    theme[.onAccent, dark: true] = source
    theme[.accent, dark: true] = source
    #expect(theme.textContrast(.accent, dark: true) == 1)
    let replacement = try #require(theme.suggestedInk(for: .onAccent, dark: true))
    theme[.onAccent, dark: true] = replacement
    #expect(theme.textContrast(.onAccent, dark: true) >= 4.5)
    let expected = try #require(OKLCH(source).hue)
    let actual = try #require(OKLCH(replacement).hue)
    #expect(abs(expected - actual) < 2)
    #expect(theme.suggestedInk(for: .onAccent, dark: true) == nil)
}
