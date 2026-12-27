import ChromaCore
import ChromaIntelligence
import Foundation
import Testing

@testable import Chroma

struct CatalogImportTests {
    private let base = DesignSystem(foundations: BrandFoundations(primary: .white))
    private let root = FileManager.default.temporaryDirectory
        .appending(path: UUID().uuidString + ".xcassets", directoryHint: .isDirectory)

    @Test
    func reviewDistinguishesTokenAndSnippetNamesFromGuessesAndReassignments() {
        for name in ["Surface/Card", "SurfaceCard", "ChromaSurface", "Surface"] {
            let asset = CatalogAsset(id: name, variants: [.light: .color(.black)], issue: nil)
            let basis = asset.basis(for: asset.suggestion)
            switch name {
            case "Surface":
                #expect(basis == .alias && asset.suggestion == .surfacePrimary)
            case "ChromaSurface":
                #expect(basis == .snippet && asset.suggestion == .surfaceCard)
            default:
                #expect(basis == .token && asset.suggestion == .surfaceCard)
            }
            #expect(asset.basis(for: .textPrimary) == .manual)
            #expect(asset.basis(for: nil) == nil)
        }
        let unsupported = CatalogAsset(id: "Surface", variants: [:], issue: "Unsupported color")
        #expect(unsupported.suggestion == nil && unsupported.basis(for: .surfacePrimary) == nil)
    }

    @Test
    func exportedCatalogRoundTripsAllCustomAndMixedVariants() async throws {
        defer { try? FileManager.default.removeItem(at: root) }
        var source = base
        source.set(.color(.black), for: .textPrimary, in: .darkHigh)
        source.set(.color(RGB(red: 1, green: 200, blue: 254)), for: .actionPrimary, in: .lightHigh)
        let package = DesignPackage(system: source, name: "ImportFixture")
        let prefix = "Sources/ImportFixture/Resources/Colors.xcassets/"
        for (path, data) in try package.files() where path.hasPrefix(prefix) {
            try write(data, at: String(path.dropFirst(prefix.count)))
        }

        let assets = try await CatalogReader.read(root)
        let mapping = CatalogMapping(assets)
        #expect(mapping.choices.count == assets.count)
        #expect(mapping.choices["Action/ActionPrimary"] == .actionPrimary)
        #expect(mapping.choices["Text/TextPrimary"] == .textPrimary)
        let restored = try #require(mapping.applying(to: base))
        for token in Token.allCases {
            for appearance in Appearance.allCases {
                #expect(restored[token, appearance] == source[token, appearance])
            }
        }
    }

    @Test
    func defaultThemeSnippetMapsSurfaceBackToCard() async throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        var source = base
        source.set(.color(.black), for: .surfaceCard, in: .light)
        source.set(.color(.white), for: .surfaceCard, in: .dark)
        let snippet = PaletteExport(theme: source.sampleTheme, format: .catalog, prefix: "Chroma")
        try snippet.writeCatalog(in: directory)
        let catalog = directory.appending(path: snippet.filename)
        let assets = try await CatalogReader.read(catalog)
        let mapping = CatalogMapping(assets)
        #expect(mapping.choices["ChromaSurface"] == .surfaceCard)
        let restored = try #require(mapping.applying(to: base))
        #expect(restored == DesignSystem(palette: base.foundations.palette, legacy: source.sampleTheme))
        #expect(!restored.isOverridden(.surfacePrimary, .light))
        #expect(!restored.isOverridden(.surfacePrimary, .dark))
    }

    @Test
    func suggestionsAreReversibleAndConflictsPreventApplying() async throws {
        defer { try? FileManager.default.removeItem(at: root) }
        let color = variant()
        for path in ["Text/Primary", "Label", "Loose color"] {
            try addSet(path, entries: [color])
        }
        let assets = try await CatalogReader.read(root)
        var plan = CatalogMapping(assets)
        #expect(plan.choices == ["Text/Primary": .textPrimary, "Label": .textPrimary])
        #expect(plan.conflicts == [.textPrimary])
        #expect(plan.duplicates.count == 2)
        #expect(plan.applying(to: base) == nil)

        plan.choices["Label"] = nil
        plan.choices["Loose color"] = .brandPrimary
        let draft = try #require(plan.applying(to: base))
        let expected = RGB(red: 255, green: 128, blue: 1)
        #expect(draft[.textPrimary, .light] == .color(expected))
        #expect(draft[.brandPrimary, .light] == .color(expected))
        #expect(draft[.actionPrimary, .light] == .color(expected))
        #expect(draft[.textPrimary, .dark] == base[.textPrimary, .dark])
        #expect(!draft.isOverridden(.brandPrimary, .darkHigh))
        #expect(base[.textPrimary, .light] == .system)
    }

    @Test
    func unsupportedSetsCannotBeAppliedAndKeepTheirOriginalBytes() async throws {
        defer { try? FileManager.default.removeItem(at: root) }
        var unknown = variant()
        unknown["appearances"] = [["appearance": "contrast", "value": "custom"]]
        var restricted = variant()
        restricted["display-gamut"] = "P3"
        try addSet("Tint", entries: [variant(space: "display-p3")])
        try addSet("PrimaryText", entries: [variant(alpha: "0.9999")])
        try addSet("Background", entries: [variant(), unknown])
        try addSet("Warning", entries: [variant(), variant()])
        try addSet("Surface", entries: [variant(red: 1.1)])
        try addSet("Label", entries: [variant(red: true)])
        try addSet("Bad", entries: [restricted])
        try write(Data("incomplete".utf8), at: "Partial.colorset/Contents.json")

        let url = root.appending(path: "Tint.colorset/Contents.json")
        let original = try Data(contentsOf: url)
        let assets = try await CatalogReader.read(root)
        #expect(assets.count == 8)
        #expect(assets.allSatisfy { $0.issue != nil && $0.variants.isEmpty })
        var plan = CatalogMapping(assets)
        #expect(plan.choices.isEmpty)
        plan.choices["Tint"] = .actionTint
        #expect(plan.applying(to: base) == nil)
        #expect(try Data(contentsOf: url) == original)
    }

    @Test
    func ignoresLinkedFoldersAndRejectsLinkedColorContents() async throws {
        defer { try? FileManager.default.removeItem(at: root) }
        try addSet("Actual/Tint", entries: [variant()])
        let manager = FileManager.default
        try manager.createSymbolicLink(
            at: root.appending(path: "Copy"), withDestinationURL: root.appending(path: "Actual"))
        let linked = root.appending(path: "Linked.colorset")
        try manager.createDirectory(at: linked, withIntermediateDirectories: true)
        try manager.createSymbolicLink(
            at: linked.appending(path: "Contents.json"),
            withDestinationURL: root.appending(path: "Actual/Tint.colorset/Contents.json"))
        let assets = try await CatalogReader.read(root)
        #expect(assets.map(\.id) == ["Actual/Tint", "Linked"])
        #expect(assets.last?.issue != nil)
        #expect(assets.first?.issue == nil)
    }

    private func variant(space: String = "srgb", red: Any = "0xFF", alpha: String = "1.000") -> [String: Any]
    {
        let components: [String: Any] = ["red": red, "green": 0.5, "blue": "0.004", "alpha": alpha]
        let color: [String: Any] = ["color-space": space, "components": components]
        return ["idiom": "universal", "color": color]
    }

    private func addSet(_ name: String, entries: [[String: Any]]) throws {
        let data = try JSONSerialization.data(withJSONObject: ["colors": entries])
        try write(data, at: "\(name).colorset/Contents.json")
    }

    private func write(_ data: Data, at path: String) throws {
        let file = root.appending(path: path)
        try FileManager.default.createDirectory(
            at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: file)
    }
}

extension CatalogImportTests {
    @Test @MainActor func importedFailuresAreVisibleBeforeOneUndoableApply() throws {
        let assets = ["ActionPrimary", "ActionOnPrimary"].map {
            CatalogAsset(id: $0, variants: [.lightHigh: .color(.white)], issue: nil)
        }
        let plan = CatalogMapping(assets)
        let proposed = try #require(plan.applying(to: base))
        #expect(
            proposed.contrastChecks.contains {
                $0.foreground == .actionOnPrimary && $0.appearance == .lightHigh && $0.passes == false
            })
        #expect(!base.isOverridden(.actionOnPrimary, .lightHigh))
        let model = StudioModel(provider: ApplePaletteProvider())
        model.load(base, title: "Before")
        let manager = UndoManager()
        manager.groupsByEvent = false
        model.undoManager = manager
        manager.beginUndoGrouping()
        model.updateSystem(proposed, action: "Import Color Assets")
        manager.endUndoGrouping()
        #expect(model.system == proposed)
        manager.undo()
        #expect(model.system == base)
    }
}
