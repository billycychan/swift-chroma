import ChromaCore
import ChromaIntelligence
import Testing

@testable import Chroma

@MainActor
struct WorkspaceTests {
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
}

@MainActor
struct SummitTests {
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
