import ChromaCore
import ChromaIntelligence
import Foundation
import Testing

@testable import Chroma

@MainActor
struct StudioPreferencesTests {
    private struct Offline: PaletteIntentProvider {
        let availability: IntelligenceAvailability = .unavailable(.disabled)
        func generateIntent(for prompt: String) async throws -> PaletteIntent {
            throw IntentError.generationFailed
        }
    }

    private func isolated(_ exercise: (UserDefaults) -> Void) throws {
        let name = "ChromaTests.\(UUID())"
        let store = try #require(UserDefaults(suiteName: name))
        defer { store.removePersistentDomain(forName: name) }
        exercise(store)
    }

    @Test func launchPreferencesAreIndependentOfTheCurrentSessionAndProject() throws {
        try isolated { store in
            let launch = PreviewDefaults(store: store)
            #expect(launch.isDefault)
            launch.canvas = .gallery
            launch.screen = .settings
            launch.desktop = true
            launch.compare = true
            launch.high = true
            launch.dark = true
            let model = StudioModel(provider: Offline())
            let original = model.system
            PreviewDefaults(store: store).apply(to: model)
            launch.reset()
            #expect(PreviewDefaults(store: store).isDefault)
            #expect(model.appearance == .darkHigh)
            #expect(model.canvas == .gallery && model.screen == .settings)
            #expect(model.comparing && model.desktop)
            #expect(model.system == original)
        }
    }

    @Test func snippetDefaultsRejectBadPrefixesAndResetOnlyTheirOwnKeys() throws {
        try isolated { store in
            store.set("bad/value", forKey: "snippet.prefix")
            store.set("future", forKey: "snippet.format")
            store.set(true, forKey: "studio.didFinishWelcome")
            store.set("Glass", forKey: "studio.material")
            let snippet = SnippetDefaults(store: store)
            #expect(snippet.prefix == "Chroma")
            #expect(snippet.format == .swift)
            snippet.prefix = "Tide2"
            snippet.prefix = "2bad"
            snippet.prefix = String(repeating: "A", count: 41)
            snippet.scope = .palette
            snippet.format = .css
            let saved = SnippetDefaults(store: store)
            let output = saved.scope.snippet(
                for: DesignSystem(palette: .sample), format: saved.format, prefix: saved.prefix)
            #expect(output.filename == "Tide2.css")
            #expect(!output.isTheme)
            snippet.reset()
            #expect(SnippetDefaults(store: store).isDefault)
            #expect(store.bool(forKey: "studio.didFinishWelcome"))
            #expect(store.string(forKey: "studio.material") == "Glass")
        }
    }

    @Test func hexCasingNeverChangesSwiftCodeOrTheSource() throws {
        try isolated { store in
            let copy = CopyPreferences(store: store)
            let color = RGB(red: 255, green: 170, blue: 15)
            #expect(copy.value(color) == "#FFAA0F")
            copy.lowercase = true
            copy.format = .swiftUI
            let saved = CopyPreferences(store: store)
            #expect(saved.value(color) == CopyFormat.swiftUI.value(color))
            #expect(saved.value(color, as: .hex) == "#ffaa0f")
            #expect(saved.value(color, as: .uiColor) == CopyFormat.uiColor.value(color))
            #expect(color.hex == "#FFAA0F")
        }
    }

    @Test func libraryOrderIsStableWithinFavoritesAndUsesNaturalNames() {
        let a = SavedPalette(name: "Sample 10", palette: .sample)
        var b = SavedPalette(name: "Sample 2", palette: .sample)
        var c = SavedPalette(name: "Sample 1", palette: .sample)
        b.favorite = true
        c.favorite = true
        let list = [a, b, c]
        #expect(LibraryOrder.favorites.arranged(list) == [b, c, a])
        #expect(LibraryOrder.name.arranged(list) == [c, b, a])
        #expect(LibraryOrder.newest.arranged(list) == list)
    }

    @Test func galleryReflowsOnlyWhenAnotherCardFits() {
        #expect(GallerySpacing.spacious.columns(in: 314) == 1)
        #expect(GallerySpacing.standard.columns(in: 520) == 2)
        #expect(GallerySpacing.spacious.columns(in: 520) == 1)
        #expect(GallerySpacing.spacious.columns(in: 680) == 2)
    }
}
