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
        #expect(GallerySection.roles == Set(Token.allCases))
        let catalog = GallerySection.catalog
        #expect(Set(catalog.map(\.title)).count == catalog.count)
        for section in catalog {
            #expect(!section.samples.isEmpty)
            #expect(Set(section.samples.map(\.title)).count == section.samples.count)
        }
        #expect(
            GallerySection.buttonStates.samples.map(\.title) == [
                "Default", "Hovered", "Pressed", "Focused", "Selected", "Disabled", "Loading",
            ])
    }

    @Test func everyButtonConfigurationShowsTheFullStateSet() throws {
        let samples = GallerySection.configurations.samples
        for name in [
            "Plain", "Gray", "Tinted", "Filled", "Borderless", "Bordered", "Bordered tinted",
            "Bordered prominent", "Glass", "Prominent glass", "Clear glass", "Prominent clear glass",
        ] {
            for state in ["Default", "Hovered", "Pressed", "Focused", "Selected", "Disabled", "Loading"] {
                let sample = try #require(samples.first { $0.title == "\(name) · \(state)" })
                if state == "Focused" { #expect(sample.node.roles.contains(.borderFocus)) }
                if state == "Disabled" {
                    #expect(sample.node.roles.isSuperset(of: [.textDisabled, .actionDisabled]))
                }
            }
        }
    }

    @Test func accessoriesDistinguishDisclosureFromDetail() throws {
        let samples = GallerySection.accessories.samples
        let disclosure = try #require(samples.first { $0.title == "Disclosure indicator" })
        let detail = try #require(samples.first { $0.title == "Detail disclosure" })
        #expect(disclosure.node.roles == [.textPrimary, .textTertiary])
        #expect(detail.node.roles == [.textPrimary, .textTertiary, .actionTint])
    }

    @Test func paletteEditsAndAppearancesKeepIndependentColors() {
        var system = DesignSystem(palette: .sample)
        let light = RGB(red: 23, green: 41, blue: 59)
        let dark = RGB(red: 180, green: 204, blue: 219)
        system.set(.color(light), for: .actionTint, in: .light)
        system.set(.color(dark), for: .actionTint, in: .dark)
        let initial = GalleryColors(system: system)
        #expect(initial.resolve(.actionTint, in: .light) == light.display)
        #expect(initial.resolve(.actionTint, in: .dark) == dark.display)
        system.set(.color(dark), for: .actionTint, in: .light)
        #expect(GalleryColors(system: system).resolve(.actionTint, in: .light) == dark.display)
        #expect(initial.resolve(.actionTint, in: .light) == light.display)
    }

    @Test func controlStatesUseDistinctPaints() throws {
        let samples = GallerySection.controlStates.samples
        for family in [
            "Checkbox", "Radio", "Segment", "Tab", "Menu item", "Sidebar row", "Link", "Disclosure",
        ] {
            for (state, token) in [
                ("Hovered", Token.fillTertiary), ("Pressed", .fillPrimary), ("Focused", .borderFocus),
                ("Selected", .selectionBackground), ("Disabled", .textDisabled),
            ] {
                let sample = try #require(samples.first { $0.title == "\(family) · \(state)" })
                #expect(sample.node.roles.contains(token))
            }
        }
    }

    @Test(arguments: Appearance.allCases)
    func contextScenesPaintTheirAssignedColors(appearance: Appearance) throws {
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
        for sample in GallerySection.contexts.samples {
            let renderer = ImageRenderer(
                content: GalleryCanvas(model: model).specimen(
                    sample, appearance: appearance, colors: GalleryColors(system: model.system)
                ).frame(
                    width: 524))
            renderer.scale = 3
            let image = try #require(renderer.cgImage)
            let counts = try opaquePixelCounts(image)
            for token in sample.node.roles {
                let color = system.preview(token, appearance)
                // Ignore isolated matches along antialiased edges.
                #expect(counts[color, default: 0] >= 100, "\(sample.title) · \(token.rawValue)")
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
    func showInGalleryRevealsEachRoleInTheCurrentAppearance(appearance: Appearance) throws {
        let model = StudioModel(provider: OfflineProvider())
        model.appearance = appearance
        let original = model.system
        for token in Token.allCases {
            model.showInGallery(token)
            #expect(model.canvas == .gallery)
            #expect(model.canvasToken == token && model.gallery.activeToken == token)
            #expect(model.gallery.reveal?.appearance == appearance)
            let reveal = try #require(model.gallery.reveal)
            let section = try #require(GallerySection.catalog.first { $0.title == reveal.section })
            try #require(section.samples.indices.contains(reveal.index))
            #expect(section.samples[reveal.index].node.roles.contains(token))
            #expect(model.canvasVisibleTokens.contains(token))
        }
        #expect(model.system == original)
    }

    @Test func galleryInspectionLeavesTheSummitExampleAvailable() {
        let model = StudioModel(provider: OfflineProvider())
        model.summit.name = "Sam"
        model.showExample(.remove)
        model.showInGallery(.brandComplementary)
        #expect(model.gallery.activeToken == .brandComplementary)
        #expect(model.example?.token == .actionDestructive)
        #expect(model.inspectedToken == .actionDestructive)
        model.clearGalleryInspection()
        #expect(model.gallery.activeToken == nil)
        model.canvas = .summit
        #expect(model.outlines(.actionDestructive, in: model.appearance))
        #expect(model.summit.name == "Sam")
    }

    @Test func selectionDoesNotScrollUntilExplicitReveal() {
        let model = StudioModel(provider: OfflineProvider())
        model.interacting = true
        model.canvas = .gallery
        model.inspectCanvas(.actionDestructive, in: .light)
        #expect(model.gallery.reveal == nil)
        #expect(model.canvasVisibleTokens.contains(.actionDestructive))
        #expect(model.canvasVisibleTokens.contains(.statusError))
        model.gallery.focused = .statusError
        #expect(model.gallery.activeToken == .statusError)
        model.gallery.hovered = .selectionBackground
        #expect(model.gallery.activeToken == .selectionBackground)
        model.showInGallery(.actionDestructive)
        #expect(model.gallery.reveal?.section == "Buttons" && model.gallery.activeToken == .actionDestructive)
        #expect(model.interacting)
    }
}
