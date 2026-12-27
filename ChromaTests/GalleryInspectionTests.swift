import ChromaCore
import ChromaIntelligence
import SwiftUI
import Testing

@testable import Chroma

@MainActor
struct GalleryInspectionTests {
    private struct OfflineProvider: PaletteIntentProvider {
        let availability: IntelligenceAvailability = .unavailable(.disabled)

        func generateIntent(for prompt: String) async throws -> PaletteIntent {
            throw IntentError.generationFailed
        }
    }

    @Test func scenePaintCoversEverySemanticRole() {
        let scenes = GalleryScenario.allCases
        let placedRoles = scenes.reduce(into: Set<Token>()) { $0.formUnion($1.scene.roles) }
        #expect(placedRoles == Set(Token.allCases))
        for scene in scenes {
            let linkedRoles = Set(Token.allCases.filter { scene.placement(of: $0) != nil })
            #expect(linkedRoles == scene.scene.roles)
        }
    }

    @Test(arguments: Appearance.allCases)
    func everyPlacementPaintsItsAssignedColor(appearance: Appearance) throws {
        let model = StudioModel(provider: OfflineProvider())
        model.canvas = .gallery
        model.appearance = appearance
        var system = model.system
        // Separate roles that normally share a value, including brand and its derived actions.
        for (index, token) in Token.allCases.enumerated() {
            let color = RGB(
                red: UInt8(13 + index % 6 * 44), green: UInt8(17 + index / 6 % 6 * 44),
                blue: UInt8(21 + index / 36 * 44))
            system.set(.color(color), for: token, in: appearance)
        }
        model.load(system, title: "Gallery")
        for scenario in GalleryScenario.allCases {
            model.gallery.scenario = scenario
            let renderer = ImageRenderer(
                content: GalleryCanvas(model: model).scene(dark: appearance.isDark, width: 524))
            renderer.scale = 3
            let image = try #require(renderer.cgImage)
            let counts = try opaquePixelCounts(image)
            for token in scenario.scene.roles {
                let color = system.preview(token, appearance)
                // Ignore isolated matches along antialiased edges.
                #expect(counts[color, default: 0] >= 100, "\(scenario.rawValue) · \(token.rawValue)")
            }
        }
    }

    private func opaquePixelCounts(_ image: CGImage) throws -> [RGB: Int] {
        let space = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        let context = try #require(
            CGContext(
                data: nil, width: image.width, height: image.height, bitsPerComponent: 8,
                bytesPerRow: image.width * 4, space: space,
                bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue
            ))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        let bytes = try #require(context.data).assumingMemoryBound(to: UInt8.self)
        return withExtendedLifetime(context) {
            var counts: [RGB: Int] = [:]
            for i in stride(from: 0, to: image.height * context.bytesPerRow, by: 4) where bytes[i + 3] == 255
            {
                let color = RGB(red: bytes[i], green: bytes[i + 1], blue: bytes[i + 2])
                counts[color, default: 0] += 1
            }
            return counts
        }
    }

    @Test(arguments: Appearance.allCases)
    func showInGalleryRevealsEachRoleInTheCurrentAppearance(appearance: Appearance) {
        let model = StudioModel(provider: OfflineProvider())
        model.appearance = appearance
        let original = model.system
        for token in Token.allCases {
            model.showInGallery(token)
            #expect(model.canvas == .gallery)
            #expect(model.canvasToken == token && model.gallery.activeToken == token)
            #expect(model.gallery.reveal?.appearance == appearance)
            #expect(model.gallery.reveal?.path == model.gallery.scenario.placement(of: token))
            #expect(model.canvasVisibleTokens.contains(token))
        }
        #expect(model.system == original)
    }

    @Test func galleryInspectionLeavesTheSummitExampleAvailable() {
        let model = StudioModel(provider: OfflineProvider())
        model.summit.name = "Sam"
        model.showExample(.remove)
        model.showInGallery(.brandComplementary)
        #expect(model.gallery.scenario == .sync)
        #expect(model.example?.token == .actionDestructive)
        #expect(model.inspectedToken == .actionDestructive)
        model.clearGalleryInspection()
        #expect(model.gallery.activeToken == nil)
        model.canvas = .summit
        #expect(model.outlines(.actionDestructive, in: model.appearance))
        #expect(model.summit.name == "Sam")
    }

    @Test func selectingAnOffSceneRoleKeepsTheSceneUntilExplicitReveal() {
        let model = StudioModel(provider: OfflineProvider())
        model.interacting = true
        model.canvas = .gallery
        model.inspectCanvas(.actionDestructive, in: .light)
        #expect(model.gallery.scenario == .account)
        #expect(!model.canvasVisibleTokens.contains(.actionDestructive))
        #expect(model.canvasVisibleTokens.contains(.statusError))
        model.gallery.focused = .statusError
        #expect(model.gallery.activeToken == .statusError)
        model.gallery.hovered = .selectionBackground
        #expect(model.gallery.activeToken == .selectionBackground)
        model.showInGallery(.actionDestructive)
        #expect(model.gallery.scenario == .confirmation && model.gallery.activeToken == .actionDestructive)
        #expect(model.interacting)
    }
}
