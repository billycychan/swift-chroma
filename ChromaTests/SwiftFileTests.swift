import ChromaCore
import ChromaIntelligence
import Foundation
import Testing

@testable import Chroma

struct SwiftFileTests {
    private let system = DesignSystem(palette: .sample)

    @Test func selectingAButtonIncludesAnOptionalLabelAndNoOtherRoles() throws {
        var selected = SwiftSelection(focusing: .role(.actionPrimary))
        #expect(selected.colors == [.role(.actionPrimary), .role(.actionOnPrimary)])
        selected.prefix = "Hike"
        let source = try SwiftColors(system: system, selection: selected).source()
        #expect(source.contains("static var hikeActionPrimary: Color"))
        #expect(source.contains("static var hikeActionOnPrimary: Color"))
        #expect(!source.contains("hikeActionSecondary"))
        #expect(!source.contains("Bundle.module"))
        selected.colors.remove(.role(.actionOnPrimary))
        let single = try SwiftColors(system: system, selection: selected).source()
        #expect(!single.contains("hikeActionOnPrimary"))
        #expect(selected.accessor(.role(.actionPrimary)) == ".hikeActionPrimary")
    }

    @Test @MainActor func newFileStartsFromTheLastExplicitSelection() {
        let model = StudioModel(provider: ApplePaletteProvider())
        #expect(model.exportFocus == .role(.actionPrimary))
        model.selectSource(3)
        #expect(model.exportFocus == .swatch(.accent))
        model.inspect(.textPrimary, in: .dark)
        #expect(model.exportFocus == .role(.textPrimary))
        model.canvas = .gallery
        model.selectSource(1)
        model.inspectCanvas(.surfaceCard, in: .light)
        #expect(model.exportFocus == .role(.surfaceCard))
    }

    @Test func addingToAnExistingFileKeepsItsPrefixAndForegroundOptOut() {
        var selection = SwiftSelection([.role(.actionPrimary)])
        selection.prefix = "Pass"
        let updated = selection.including(.role(.actionPrimary)).including(.swatch(.secondary))
        #expect(updated.colors == [.role(.actionPrimary), .swatch(.secondary)])
        #expect(updated.accessor(.swatch(.secondary)) == ".passSourceSecondary")
    }

    @Test func fixedAndMixedValuesKeepTheirIdentitiesAcrossAppearances() throws {
        var draft = system
        draft.set(.color(RGB(red: 1, green: 2, blue: 3)), for: .surfaceCard, in: .darkHigh)
        let selected = SwiftSelection([.role(.surfaceCard), .swatch(.primary)])
        let output = SwiftColors(system: draft, selection: selected)
        let source = try output.source()
        let record = SwiftFileRecord(output: output, source: source)
        #expect(source.contains(".secondarySystemGroupedBackground"))
        #expect(source.contains(".controlBackgroundColor"))
        #expect(source.contains("darkHigh: rgb(0x010203)"))
        #expect(record.value(.surfaceCard, in: .dark) == .system)
        #expect(record.values[.swatch(.primary)] == [system.foundations[.primary].hex])
        #expect(source.contains("appSourcePrimary"))
        let fixed = try SwiftColors(system: draft, selection: SwiftSelection([.swatch(.accent)])).source()
        #expect(!fixed.contains("adaptive("))
        #expect(!fixed.contains("appSurfaceCard"))
    }

    @Test func everyExportedNameIsUniqueAndOrderIsStable() throws {
        let colors = SwiftColor.roles + SwiftColor.swatches
        let a = SwiftSelection(Set(colors))
        let b = SwiftSelection(Set(colors.reversed()))
        #expect(Set(colors.map(a.accessor)).count == colors.count)
        let first = try SwiftColors(system: system, selection: a).source()
        #expect(try SwiftColors(system: system, selection: b).source() == first)
    }

    @Test(arguments: ["", "../Test", "1", "app", "Blue Red", String(repeating: "A", count: 33)])
    func invalidNamesCannotGenerateSwift(_ prefix: String) {
        var selection = SwiftSelection(focusing: .role(.textPrimary))
        selection.prefix = prefix
        #expect(throws: CocoaError.self) { try SwiftColors(system: system, selection: selection).source() }
    }

    @Test func fileReviewIncludesRenamesRemovalsAndChangesToTheLabel() throws {
        var draft = DesignSystem(foundations: BrandFoundations(primary: try #require(RGB(hex: "236455"))))
        var selection = SwiftSelection(focusing: .role(.actionPrimary))
        selection.select(.swatch(.accent))
        let original = SwiftColors(system: draft, selection: selection)
        let old = SwiftFileRecord(output: original, source: try original.source())
        draft.set(.color(try #require(RGB(hex: "FFD25A"))), for: .actionPrimary, in: .light)
        selection.prefix = "Pass"
        selection.colors.remove(.swatch(.accent))
        selection.select(.role(.surfaceCard))
        let changed = SwiftColors(system: draft, selection: selection)
        let new = SwiftFileRecord(output: changed, source: try changed.source())
        #expect(old.changes(from: old).isEmpty)
        let changes = new.changes(from: old)
        #expect(changes.count == 4)
        #expect(changes.contains { $0.id == .role(.actionOnPrimary) && $0.details.count == 2 })
        #expect(new.value(.actionOnPrimary, in: .light) == .color(.black))
        #expect(changes.flatMap(\.details).contains("Remove .appSourceAccent"))
        #expect(changes.flatMap(\.details).contains("Add .passSurfaceCard"))
    }

    @Test func changedFileStopsUpdateAndSaveAsNeverOverwrites() async throws {
        let url = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString + ".swift")
        defer { try? FileManager.default.removeItem(at: url) }
        let output = SwiftColors(system: system, selection: SwiftSelection(focusing: .role(.actionPrimary)))
        let source = try output.source()
        let record = SwiftFileRecord(output: output, source: source)
        try await SwiftFileRecord.write(source, to: url, replacing: nil)
        await #expect(throws: CocoaError.self) {
            try await SwiftFileRecord.write("different", to: url, replacing: nil)
        }
        try await SwiftFileRecord.write("updated", to: url, replacing: record)
        await #expect(throws: SwiftFileRecord.Conflict.self) {
            try await SwiftFileRecord.write("stale", to: url, replacing: record)
        }
        #expect(try String(contentsOf: url, encoding: .utf8) == "updated")
    }

    @Test @MainActor func rememberedSwiftFilesStaySeparateFromPackagesAndSnapshots() throws {
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let url = FileManager.default.temporaryDirectory.appending(path: suite + ".swift")
        defer { try? FileManager.default.removeItem(at: url) }
        let output = SwiftColors(
            system: system, selection: SwiftSelection([.swatch(.primary), .role(.surfaceCard)]))
        let source = try output.source()
        try source.write(to: url, atomically: true, encoding: .utf8)
        let record = SwiftFileRecord(output: output, source: source)
        let store = PackageBookmarks(defaults: defaults)
        let id = try store.remember(url, swiftFile: record)
        let model = StudioModel(provider: ApplePaletteProvider(), packages: store)
        model.options.swiftFileID = id
        let bytes = try JSONEncoder().encode(model.snapshot)
        #expect(!String(decoding: bytes, as: UTF8.self).contains(suite))
        let restored = PackageBookmarks(defaults: defaults)
        let reopened = StudioModel(provider: ApplePaletteProvider(), packages: restored)
        reopened.open(try JSONDecoder().decode(SavedPalette.self, from: bytes))
        #expect(restored.packages.isEmpty)
        let file = try #require(reopened.swiftFile)
        #expect(file.record == record)
        reopened.forgetFile(file)
        #expect(reopened.swiftFile == nil)
        #expect(PackageBookmarks(defaults: defaults).files.isEmpty)
        #expect(try String(contentsOf: url, encoding: .utf8) == source)
    }
}
