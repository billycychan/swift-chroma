import ChromaCore
import ChromaIntelligence
import Testing

@testable import Chroma

@MainActor
struct SummitInspectionTests {
    @Test func mapPreservesEveryRoleInOrderEvenWhenSamplesMatch() {
        let roles = TokenMap.groups.flatMap { $0 }
        #expect(roles == Token.allCases)
        #expect(roles.count == 46)
        #expect(TokenMap.groups.count == 10)
        #expect(TokenMap.groups.allSatisfy { $0.count <= 7 })
        let model = StudioModel(provider: ApplePaletteProvider())
        #expect(
            model.system.preview(.actionDestructive, .light) == model.system.preview(.statusError, .light))
        #expect(model.visibleTokens.count == 12)
        #expect(model.visibleTokens.contains(.statusSuccess))
        #expect(!model.visibleTokens.contains(.statusError))
        #expect(!model.visibleTokens.contains(.brandPrimary))
    }

    @Test func inspectorExamplesCoverOnlyRolesOutsideSummit() {
        let placements = SummitScreen.allCases.reduce(into: Set<Token>()) {
            $0.formUnion($1.tokens(desktop: true))
            $0.formUnion($1.tokens(desktop: false))
        }
        let samples = Set(Token.allCases.filter { InspectorSample($0) != nil })
        #expect(samples.count == 21)
        #expect(samples == Set(Token.allCases).subtracting(placements))
    }

    @Test func everyPlacementRevealsItsRoleWithoutEditingTheProject() {
        let model = StudioModel(provider: ApplePaletteProvider())
        let original = model.system
        var placed = Set<Token>()
        for desktop in [false, true] {
            model.desktop = desktop
            for screen in SummitScreen.allCases {
                let inventory = screen.tokens(desktop: desktop)
                for token in inventory {
                    model.inspect(token, in: .darkHigh)
                    model.showUsage(on: screen)
                    #expect(model.visibleTokens.contains(token))
                    #expect(model.visibleTokens.isSubset(of: inventory))
                    #expect(model.outlines(token, in: .darkHigh))
                    placed.insert(token)
                    model.stopHighlighting()
                }
            }
            #expect(placed.count == (desktop ? 25 : 21))
        }
        for token in Token.allCases where !placed.contains(token) {
            model.inspect(token, in: .light)
            #expect(model.usageScreens.isEmpty)
        }
        #expect(model.system == original)
    }

    @Test func stateMenuPreviewsAreTemporaryEvenWhenChained() {
        let model = StudioModel(provider: ApplePaletteProvider())
        model.desktop = true
        model.screen = .detail
        model.appearance = .darkHigh
        model.summit.favorites = []
        model.summit.query = "No matches"
        model.summit.offline = false
        let original = model.system
        for state in SummitExample.allCases {
            model.showExample(state)
            #expect(model.visibleTokens.contains(state.target.token))
            #expect(model.inspectedToken == state.target.token)
            #expect(model.appearance == .darkHigh)
            switch state {
            case .error: #expect(model.previewSession.route.state == .statusError)
            case .remove: #expect(!model.desktop && model.previewSession.revealed != nil)
            case .placeholder: #expect(model.previewSession.name.isEmpty)
            case .preferences: #expect(model.previewSession.offline && model.previewSession.alerts)
            case .selection: #expect(model.desktop)
            }
        }
        model.stopHighlighting()
        #expect(model.screen == .detail && model.desktop)
        #expect(!model.summit.offline && !model.summit.alerts)
        #expect(model.summit.name == "Alex" && model.summit.favorites.isEmpty)
        #expect(model.summit.query == "No matches" && model.summit.route.id == Trail.cascade.id)
        #expect(model.system == original)
    }

    @Test func exampleRestoresScreenAndFilteredSessionAcrossRelatedRoles() throws {
        let model = StudioModel(provider: ApplePaletteProvider())
        model.summit.query = "not a trail"
        model.summit.favorites.removeAll()
        model.summit.favoritesOnly = true
        model.summit.tracking = true
        model.interacting = true
        model.inspect(.statusError, in: .dark)
        #expect(!model.interacting)
        #expect(!model.visibleTokens.contains(.statusError))
        model.showUsage(on: .detail)
        #expect(model.previewSession.route.id == "Glacier Pass")
        #expect(model.visibleTokens.contains(.statusError))
        model.inspect(.actionOnPrimary, in: .dark)
        #expect(model.previewSession.route.id == "Glacier Pass")
        model.inspect(.actionDestructive, in: .dark)
        model.showUsage(on: .list)
        let revealed = try #require(model.previewSession.revealed)
        #expect(model.previewSession.favorites.contains(revealed))
        #expect(model.visibleTokens.contains(.actionDestructive))
        model.inspect(.textPlaceholder, in: .dark)
        model.showUsage(on: .settings)
        #expect(model.previewSession.name.isEmpty)
        model.stopHighlighting()
        #expect(model.screen == .detail && !model.desktop)
        #expect(model.previewSession.query == "not a trail")
        #expect(model.previewSession.favoritesOnly && model.previewSession.favorites.isEmpty)
        #expect(model.previewSession.route.id == Trail.cascade.id && model.previewSession.tracking)
        #expect(model.previewSession.name == "Alex")
    }

    @Test func inViewFollowsFilteredRowsSwipesAndDesktopSelection() {
        let model = StudioModel(provider: ApplePaletteProvider())
        model.screen = .list
        model.summit.query = "Mirror Lake"
        #expect(model.visibleTokens.contains(.statusInformation))
        #expect(!model.visibleTokens.contains(.statusError))
        model.summit.favorite(Trail.routes[1])
        model.summit.revealed = "Mirror Lake"
        #expect(model.visibleTokens.contains(.actionDestructive))
        #expect(!model.visibleTokens.contains(.statusInformation))
        model.summit.query = "empty"
        #expect(!model.visibleTokens.contains(.separatorStandard))
        #expect(!model.visibleTokens.contains(.actionDestructive))
        model.inspect(.selectionBackground, in: .light)
        #expect(!model.desktop)
        model.toggleHighlights()
        #expect(model.desktop && model.visibleTokens.contains(.selectionBackground))
        #expect(model.visibleTokens.contains(.separatorStandard))
        model.stopHighlighting()
        #expect(!model.desktop && model.screen == .list)
    }

    @Test func transientHighlightAndBrandDependenciesRespectAppearancePins() {
        let model = StudioModel(provider: ApplePaletteProvider())
        model.inspect(.actionOnPrimary, in: .light)
        model.hoveredToken = .brandPrimary
        #expect(model.outlines(.actionPrimary, in: .light))
        #expect(model.outlines(.actionTint, in: .light))
        #expect(!model.outlines(.actionOnPrimary, in: .light))
        let exact = model.system.preview(.actionPrimary, .light)
        model.setToken(.color(exact), for: .actionPrimary, in: .light)
        #expect(!model.outlines(.actionPrimary, in: .light))
        #expect(model.outlines(.actionPrimary, in: .dark))
        model.hoveredToken = nil
        #expect(model.outlines(.actionOnPrimary, in: .light))
        #expect(model.inspectedToken == .actionOnPrimary)
        model.interacting = true
        #expect(!model.outlines(.actionOnPrimary, in: .light))
    }
}

@MainActor
struct SummitPaintTests {
    @Test func explicitValuesMatchTheDeviceAndInspectorInEveryAppearance() {
        let rgb = RGB(red: 123, green: 45, blue: 65)
        var system = DesignSystem(palette: .sample)
        for mode in Appearance.allCases {
            system.set(.color(rgb), for: .textSecondary, in: mode)
            for desktop in [true, false] {
                let sample = SummitPaint(system, .textSecondary, mode, desktop: desktop)
                #expect(sample.rgb == rgb)
                #expect(sample.swatch == sample.color)
                #expect(sample.opacity == 1)
                #expect(sample.value == rgb.hex)
            }
        }
    }
}
