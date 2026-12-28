import ChromaCore
import ChromaIntelligence
import Foundation
import Testing

@testable import Chroma

@MainActor
struct WorkspaceTests {
    @Test func assignmentLabelsDistinguishNativePinsFromFixedRGBAndGeneratedColors() {
        var system = DesignSystem(palette: .sample)
        #expect(system.assignmentLabel(.actionPrimary, in: .light) == "Automatic · Generated")
        #expect(system.assignmentLabel(.textPrimary, in: .dark) == "Automatic · System")
        system.set(.system, for: .textPrimary, in: .dark)
        #expect(system.assignmentLabel(.textPrimary, in: .dark) == "Pinned · System")
        let sample = system.preview(.textPrimary, .dark)
        system.set(.color(sample), for: .textPrimary, in: .dark)
        #expect(system.assignmentLabel(.textPrimary, in: .dark) == "Pinned · Fixed RGB")
        system.set(nil, for: .textPrimary, in: .dark)
        #expect(system.assignmentLabel(.textPrimary, in: .dark) == "Automatic · System")
    }

    @Test func neutralWorkspaceSuppressesDecorationWithoutDiscardingCustomSettings() {
        let style = StudioAppearance.Style(material: .glass, glow: 0.55, grid: true)
        for reduce in [true, false] {
            let neutral = style.resolved(neutral: true, reduceTransparency: reduce)
            #expect(neutral.material == .solid && neutral.glow == 0 && !neutral.grid)
            let custom = style.resolved(neutral: false, reduceTransparency: reduce)
            #expect(custom.material == (reduce ? .solid : .glass))
            #expect(custom.glow == 0.55 && custom.grid)
        }
    }

    @Test func quickShadesMatchBrandToneOrderAndKeepTheSourceMarker() {
        for color in Palette.sample.colors + [.white, .black] {
            let quick = PerceptualScale(color)
            let indices = quick.lightToDark
            #expect(indices.count == 5)
            #expect(indices.filter { quick.colors[$0] == color }.contains(quick.sourceIndex))
            let lightness = indices.map { OKLCH(quick.colors[$0]).lightness }
            #expect(lightness == lightness.sorted(by: >))
            let brand = TonalScale(color)
            #expect(brand.colors[brand.sourceIndex] == color)
            #expect(brand.colors == BrandFoundations(primary: color).scale(.primary).colors)
        }
    }

    @Test func searchByPathAliasPlatformPinAndExactValue() {
        var system = DesignSystem(palette: .sample)
        system.set(.color(RGB(red: 1, green: 17, blue: 211)), for: .actionPrimary, in: .darkHigh)
        #expect(system.matching("THEME.text.disabled", in: .light) == [.textDisabled])
        #expect(system.matching("primary button", in: .dark).contains(.actionOnPrimary))
        #expect(system.matching("system secondaryLabelColor", in: .light) == [.textSecondary])
        #expect(system.matching("pinned #0111d3", in: .darkHigh) == [.actionPrimary])
        #expect(system.matching("pinned #0111d3", in: .dark).isEmpty)
        #expect(system.matching(" ", in: .light) == Token.allCases)
    }

    @Test func editorAcceptsPastedHexWithoutChangingTheSystemSampleRule() {
        let edit = ColorEditSource(original: .black, tokenValue: .system)
        #expect(edit.colorToApply(hex: "  #FFffff\n") == .white)
        #expect(edit.colorToApply(hex: " #000000 ") == nil)
        #expect(edit.colorToApply(hex: "FF FF FF") == nil)
        #expect(edit.colorToApply(hex: "#FFFFFFFF") == nil)
    }

    @Test func keyboardSearchCommitsTheHighlightedRoleAndResetsWhenTheQueryChanges() {
        let system = DesignSystem(palette: .sample)
        var search = RoleSearch()
        search.query = "start hike"
        let matches = system.matching(search.query, in: .light)
        #expect(search.selection(in: matches) == .actionPrimary)
        search.move(by: 1, in: matches)
        #expect(search.selection(in: matches) == .actionOnPrimary)
        search.query = "start"
        #expect(search.selection(in: system.matching(search.query, in: .light)) == .actionPrimary)
        #expect(search.selection(in: []) == nil)
    }

    @Test func generatedSearchExcludesSystemReferencesAndExplicitPins() {
        var system = DesignSystem(palette: .sample)
        let original = system[.actionPrimary, .light]
        system.set(original, for: .actionPrimary, in: .light)
        #expect(!system.matching("generated", in: .light).contains(.actionPrimary))
        #expect(system.matching("generated", in: .dark).contains(.actionPrimary))
        #expect(!system.matching("generated", in: .dark).contains(.textPrimary))
        system.set(nil, for: .actionPrimary, in: .light)
        #expect(system.matching("generated action.primary", in: .light) == [.actionPrimary])
    }

    @Test func inspectorContrastIncludesEitherSideOnlyInTheSelectedAppearance() {
        let system = DesignSystem(palette: .sample)
        let fill = system.contrastChecks(for: .actionPrimary, in: .darkHigh)
        let ink = system.contrastChecks(for: .actionOnPrimary, in: .darkHigh)
        #expect(fill.count == 1)
        #expect(fill.first?.appearance == .darkHigh)
        #expect(fill.first?.foreground == .actionOnPrimary)
        #expect(fill.first?.background == .actionPrimary)
        #expect(ink == fill)
        #expect(system.contrastChecks(for: .brandPrimary, in: .light).isEmpty)
    }

    @Test func searchIncludesSummitComponentsAndHiddenExamples() {
        let system = DesignSystem(palette: .sample)
        #expect(system.matching("Start hike", in: .light) == [.actionPrimary, .actionOnPrimary])
        #expect(system.matching("start hike label", in: .dark) == [.actionOnPrimary])
        #expect(system.matching("display name", in: .lightHigh) == [.textPlaceholder])
        #expect(system.matching("swipe bookmark", in: .darkHigh) == [.actionDestructive])
        #expect(system.matching("Mac sidebar", in: .dark).contains(.selectionForeground))
        #expect(!system.matching("placeholder #666666", in: .light).contains(.textPlaceholder))
    }

    @Test func inspectionSynchronizesAppearanceWithoutChangingProject() {
        let model = StudioModel(provider: ApplePaletteProvider())
        let original = model.system
        model.focusedCanvas = true
        model.comparing = true
        for appearance in Appearance.allCases {
            model.inspect(.textPrimary, in: appearance)
            #expect(model.appearance == appearance)
            #expect(model.inspectedToken == .textPrimary)
            #expect(model.comparing && !model.focusedCanvas)
        }
        #expect(model.system == original)
    }

    @Test func sidebarSelectionUpdatesInspectorWithoutRequestingScroll() {
        let model = StudioModel(provider: ApplePaletteProvider())
        let initialRequest = model.tokenRevealRequest
        model.inspect(.textPrimary, in: .light, revealInBrowser: false)
        #expect(model.inspectedToken == .textPrimary)
        #expect(model.tokenRevealRequest == initialRequest)

        model.inspect(.textPrimary, in: .light)
        #expect(model.tokenRevealRequest == initialRequest + 1)
    }
}

@MainActor
struct SummitTests {
    @Test func trailArtworkIsExcludedFromTheTokenInventory() {
        let brandColors: Set<Token> = [
            .brandPrimary, .brandSecondary, .brandTertiary, .brandAccent, .brandComplementary,
        ]
        for desktop in [false, true] {
            #expect(SummitScreen.list.tokens(desktop: desktop).isDisjoint(with: brandColors))
            #expect(SummitScreen.detail.tokens(desktop: desktop).isDisjoint(with: brandColors))
            #expect(
                SummitScreen.settings.tokens(desktop: desktop).intersection(brandColors) == [.brandSecondary])
        }
        #expect(Token.brandSecondary.componentUsage == "Profile icon")
    }

    @Test func sharedSessionAndUsage() {
        var session = SummitSession()
        session.query = "CASCADES"
        #expect(session.filtered.map(\.id) == [Trail.cascade.id])
        session.favoritesOnly = true
        session.favorite(.cascade)
        #expect(session.filtered.isEmpty)
        session.metric = false
        #expect(session.distance(.cascade).hasSuffix(" mi"))
        for screen in SummitScreen.allCases {
            #expect(screen.tokens(desktop: true).contains(.selectionForeground))
            #expect(!screen.tokens(desktop: false).contains(.selectionForeground))
            #expect(screen.tokens(desktop: false).contains(.textPrimary))
        }
        #expect(SummitScreen.detail.tokens(desktop: false).contains(.actionOnPrimary))
        #expect(SummitScreen.settings.tokens(desktop: false).contains(.actionDestructive))
    }
}

@Test @MainActor func contrastChangesAreReviewedAndUndoneTogether() {
    let model = StudioModel(provider: ApplePaletteProvider())
    for mode in Appearance.allCases {
        model.setToken(.color(.white), for: .actionPrimary, in: mode)
        model.setToken(.color(.white), for: .actionOnPrimary, in: mode)
    }
    let before = model.system
    let proposed = before.repairingContrast()
    let changed = SystemChange.between(before, proposed)
    #expect(Set(changed.map(\.token)) == [.actionOnPrimary])
    #expect(changed.count == 4)
    #expect(model.system == before)
    let undo = UndoManager()
    undo.groupsByEvent = false
    model.undoManager = undo
    undo.beginUndoGrouping()
    model.updateSystem(proposed, action: "Repair Contrast")
    undo.endUndoGrouping()
    #expect(!model.system.contrastChecks.contains { $0.passes == false })
    undo.undo()
    #expect(model.system == before)
}

@MainActor
struct ContrastInspectionTests {
    @Test func deviceChecklistsIncludeOnlyUnmeasuredPairsOnceInTheirAppearance() throws {
        var system = DesignSystem(palette: .sample)
        system.set(.color(.black), for: .textPrimary, in: .light)
        system.set(.color(.white), for: .surfaceCard, in: .light)
        let checks = system.contrastChecks
        let groups = DeviceChecklist.groups(checks)
        #expect(groups.map(\.id) == Appearance.allCases)
        #expect(groups.flatMap(\.checks).count == ContrastCoverage(checks).estimated)
        #expect(Set(groups.flatMap(\.checks)) == Set(checks.filter { $0.confidence != .exact }))
        #expect(DeviceChecklist.groups(checks.filter { $0.confidence == .exact }).isEmpty)
        for group in groups {
            #expect(group.checks.allSatisfy { $0.appearance == group.id })
            #expect(group.text.hasPrefix("Verify on device · \(group.id.title)"))
            #expect(group.text.split(separator: "\n").count == group.checks.count + 1)
            let row = try #require(group.checks.first)
            #expect(group.text.contains("- [ ] \(row.foreground.rawValue) on \(row.background.rawValue)"))
        }
    }

    @Test func macAndPairLabUseTheSameSamplesWithoutPinningTheSurface() throws {
        let system = DesignSystem(palette: .sample)
        let samples = Appearance.contrastSamples()
        for mode in Appearance.allCases {
            let rows = system.contrastChecks(for: .backgroundPrimary, in: mode, using: samples)
            let row = try #require(
                rows.first { $0.foreground == .textSecondary && $0.background == .backgroundPrimary })
            #expect(row.confidence == .platformEstimate)
            #expect(row.ink.rgb == SummitPaint(system, .textSecondary, mode, desktop: true).rgb)
            var pair = PairDraft(row, in: system, using: samples)
            #expect(pair.evaluation == row)
            #expect(pair.result == system)
            pair.foreground = row.ink.rgb == .white ? .black : .white
            #expect(pair.result[.backgroundPrimary, mode] == .system)
            #expect(pair.evaluation.confidence == .platformEstimate)
            pair.background = row.surface.rgb == .white ? .black : .white
            #expect(pair.evaluation.confidence == .exact)
        }
    }

    @Test func conditionalElementsRevealWithoutChangingSession() throws {
        let model = StudioModel(provider: ApplePaletteProvider())
        model.summit.favorites.removeAll()
        model.summit.query = "No match"
        model.interacting = true
        let check = try #require(
            model.system.contrastChecks.first {
                $0.foreground == .actionDestructive && $0.background == .backgroundPrimary
                    && $0.appearance == .darkHigh
            })
        model.reveal(check)
        #expect(model.screen == .list && model.highlighting && !model.interacting)
        #expect(model.appearance == .darkHigh)
        let preview = DevicePreview(model: model, dark: true)
        let sample = preview.session
        #expect(sample.favorites.contains(try #require(sample.revealed)))
        #expect(!sample.filtered.isEmpty)
        #expect(model.summit.filtered.isEmpty && model.summit.favorites.isEmpty)
        model.screen = .detail
        model.inspectedToken = .statusError
        #expect(preview.route.state == .statusError)
        #expect(model.summit.route.id == Trail.cascade.id)
        model.screen = .settings
        model.inspectedToken = .textPlaceholder
        #expect(preview.session.name.isEmpty && model.summit.name == "Alex")
        model.highlighting = false
        #expect(preview.session.name == "Alex")
    }

    @Test func editsPropagateAcrossScreensAndDevicesWithoutCrossingAppearances() {
        let model = StudioModel(provider: ApplePaletteProvider())
        let chosen = RGB(red: 1, green: 22, blue: 33)
        model.inspect(.textPrimary, in: .darkHigh)
        model.setToken(.color(chosen), for: .textPrimary, in: model.appearance)
        for screen in SummitScreen.allCases {
            model.screen = screen
            for desktop in [false, true] {
                model.desktop = desktop
                let preview = DevicePreview(model: model, dark: true)
                #expect(preview.mode == .darkHigh)
                #expect(preview.color(.textPrimary) == chosen.display)
            }
        }
        #expect(model.system[.textPrimary, .lightHigh] == .system)
        #expect(model.system[.textPrimary, .dark] == .system)
    }
}

@Test @MainActor func reportFindsSettingsPlaceholderAndMacChrome() throws {
    let model = StudioModel(provider: ApplePaletteProvider())
    for (ink, surface, target) in [
        (Token.textPlaceholder, Token.backgroundGroupedSecondary, 4.5),
        (.textSecondary, .surfaceSecondary, 4.5), (.actionTint, .surfaceElevated, 3),
    ] {
        model.desktop = false
        model.setToken(.color(.white), for: ink, in: .dark)
        model.setToken(.color(.white), for: surface, in: .dark)
        let check = try #require(
            model.system.contrastChecks.first {
                $0.foreground == ink && $0.background == surface && $0.appearance == .dark
            })
        #expect(check.minimum == target && check.passes == false)
        model.reveal(check)
        #expect(model.desktop == surface.macOnly)
        #expect(model.visibleTokens.isSuperset(of: [ink, surface]))
    }
}
