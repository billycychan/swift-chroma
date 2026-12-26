import ChromaCore
import Testing

@Test
func tokenPathsAndAppearanceAxesAreStable() {
    #expect(Appearance.allCases == [.light, .dark, .lightHigh, .darkHigh])
    #expect(Appearance.allCases.filter(\.isDark) == [.dark, .darkHigh])
    #expect(Appearance.allCases.filter(\.isHigh) == [.lightHigh, .darkHigh])
    #expect(Token.actionOnPrimary.rawValue == "action.onPrimary")
    #expect(Token.backgroundGroupedSecondary.title == "Grouped secondary")
    for token in Token.allCases {
        #expect(token.rawValue == token.group + "." + token.name)
        #expect(!token.title.isEmpty)
    }
}

@Test(arguments: ["000000", "FFFFFF", "777777", "FF0000", "00FF00", "0000FF", "F9CE82", "277D87"])
func adaptiveActionsRetainTheSourceAndHaveLegibleLabels(_ hex: String) throws {
    let source = try #require(RGB(hex: hex))
    let foundations = BrandFoundations(primary: source)
    let system = DesignSystem(foundations: foundations)
    #expect(system[.brandPrimary, .light] == .color(source))
    #expect(system[.brandSecondary, .light] == .color(foundations[.secondary]))
    #expect(system[.brandTertiary, .light] == .color(foundations[.tertiary]))
    #expect(system[.brandAccent, .light] == .color(foundations[.accent]))
    #expect(system[.brandComplementary, .light] == .color(foundations[.complementary]))

    for appearance in Appearance.allCases {
        for (action, label) in [
            (Token.actionPrimary, Token.actionOnPrimary), (.actionSecondary, .actionOnSecondary),
        ] {
            let fill = system.preview(action, appearance)
            let ink = system.preview(label, appearance)
            #expect(system[action, appearance] == .color(fill))
            #expect(system[label, appearance] == .color(ink))
            #expect(TextContrast(ink, on: fill).normalAA)
            if appearance.isHigh { #expect(TextContrast(ink, on: fill).normalAAA) }
        }
    }
}

@Test
func overridesFlowThroughDependenciesOnlyWithinTheChosenAppearance() {
    let original = DesignSystem(foundations: BrandFoundations(primary: .black))
    var system = original
    system.set(.color(.white), for: .brandPrimary, in: .light)
    #expect(system[.actionPrimary, .light] == .color(.white))
    #expect(system[.actionOnPrimary, .light] == .color(.black))
    #expect(system[.actionTint, .light] != original[.actionTint, .light])
    #expect(system[.actionSecondary, .light] == original[.actionSecondary, .light])
    for appearance in Appearance.allCases where appearance != .light {
        for token in Token.allCases {
            #expect(system[token, appearance] == original[token, appearance])
        }
    }
    system.set(.color(.black), for: .actionPrimary, in: .light)
    #expect(system[.actionOnPrimary, .light] == .color(.white))
    system.set(nil, for: .actionPrimary, in: .light)
    #expect(system[.actionOnPrimary, .light] == .color(.black))
    system.set(nil, for: .brandPrimary, in: .light)
    #expect(system == original)
}

@Test
func matchingValuesRemainPinnedAndResetToTheLatestBrand() {
    let original = BrandFoundations(primary: .black)
    var system = DesignSystem(foundations: original)
    system.set(system[.actionOnPrimary, .light], for: .actionOnPrimary, in: .light)
    #expect(system.isOverridden(.actionOnPrimary, .light))
    #expect(system != DesignSystem(foundations: original))
    let revised = BrandFoundations(primary: .white)
    system.rebase(revised)
    #expect(system[.actionPrimary, .light] == .color(.white))
    // A deliberately pinned label is preserved even when it now needs attention.
    #expect(system[.actionOnPrimary, .light] == .color(.white))
    system.set(nil, for: .actionOnPrimary, in: .light)
    #expect(system[.actionOnPrimary, .light] == .color(.black))
    #expect(system == DesignSystem(foundations: revised))
}

@Test
func systemReferencesSurviveIndividualOverridesAndRejectUnsupportedAssignments() {
    let original = DesignSystem(foundations: BrandFoundations(palette: .sample))
    #expect(original[.textPrimary, .light] == .system)
    #expect(original[.surfaceCard, .darkHigh] == .system)
    #expect(original[.actionDestructive, .dark] == .system)
    for token in Token.allCases {
        var system = original
        let native = system.supportsSystem(token)
        for appearance in Appearance.allCases {
            #expect((system[token, appearance] == .system) == native)
        }
        system.set(.color(.white), for: token, in: .lightHigh)
        #expect(system[token, .lightHigh] == .color(.white))
        #expect(system.preview(token, .lightHigh) == .white)
        #expect(system[token, .light] == original[token, .light])
        system.set(.system, for: token, in: .lightHigh)
        #expect(system[token, .lightHigh] == (native ? .system : .color(.white)))
        #expect(system.isOverridden(token, .lightHigh))
        system.set(nil, for: token, in: .lightHigh)
        #expect(system == original)
    }
}
