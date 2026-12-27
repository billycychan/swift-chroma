import ChromaCore
import ChromaIntelligence
import Foundation
import Testing

@testable import Chroma

@MainActor
struct ProjectTests {
    @Test func savingAnOpenedSnapshotCreatesAnIndependentCopy() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let library = PaletteLibrary(directory: directory)
        let model = StudioModel(provider: ApplePaletteProvider())
        let first = model.snapshot
        try library.save(first)
        model.open(first)
        model.setToken(.color(.black), for: .surfaceCard, in: .lightHigh)
        let second = model.snapshot
        try library.save(second)
        library.read()
        #expect(first.name == second.name && first.id != second.id)
        #expect(first.system != second.system)
        #expect(library.items == [second, first])
    }

    @Test func libraryKeepsExactPinsChoicesAndLegacyEntries() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let library = PaletteLibrary(directory: directory)
        library.read()
        let legacy = SavedPalette(name: "Old", palette: .sample, theme: InterfaceTheme(palette: .sample))
        try library.save(legacy)
        let model = StudioModel(provider: ApplePaletteProvider())
        model.toggleLock(3)
        model.selection = 2
        model.options = ProjectOptions(module: "Atlas", harmony: .analogous, useSelectedBase: true)
        model.setToken(model.system[.actionPrimary, .dark], for: .actionPrimary, in: .dark)
        model.setToken(.system, for: .textPrimary, in: .lightHigh)
        model.setToken(.color(RGB(red: 1, green: 2, blue: 3)), for: .statusInformation, in: .darkHigh)
        model.prompt = "Private prompt"
        let entry = model.snapshot
        try library.save(entry)
        let file = directory.appending(path: "Palettes.json")
        let bytes = try Data(contentsOf: file)
        let object = try JSONSerialization.jsonObject(with: bytes) as? [String: Any]
        #expect(object?["version"] as? Int == 3)
        #expect(!String(decoding: bytes, as: UTF8.self).contains(model.prompt))
        library.read()
        #expect(library.items == [entry, legacy])
        let saved = try #require(library.items.first)
        #expect(saved.system == model.system)
        #expect(saved.matches("#010203"))
        let second = StudioModel(provider: ApplePaletteProvider())
        second.exportDirectory = directory
        let undo = UndoManager()
        undo.groupsByEvent = false
        second.undoManager = undo
        undo.beginUndoGrouping()
        second.open(saved)
        undo.endUndoGrouping()
        #expect(second.options == model.options && second.locked == [3] && second.selection == 2)
        #expect(second.exportDirectory == nil)
        undo.undo()
        #expect(second.options == ProjectOptions() && second.exportDirectory == directory)
        let corrupt = Data(
            String(decoding: bytes, as: UTF8.self).replacingOccurrences(of: "#010203", with: "invalid").utf8)
        try corrupt.write(to: file)
        library.read()
        #expect(library.loadError != nil)
        #expect(throws: CocoaError.self) { try library.remove(entry) }
        #expect(try Data(contentsOf: file) == corrupt)
    }
}

struct RegenerationTests {
    private let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    private let package = DesignPackage(system: DesignSystem(palette: .sample), name: "Atlas")

    private func create() throws -> URL {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        return try package.create(in: directory)
    }

    @Test func noOpPreservesIdentityAndUpdateKeepsCustomCode() throws {
        let root = try create()
        defer { try? FileManager.default.removeItem(at: directory) }
        let custom = root.appending(path: "Sources/Atlas/Extensions.swift")
        try Data("// mine".utf8).write(to: custom)
        let manifest = root.appending(path: "ChromaManifest.json")
        let timestamp = Date(timeIntervalSince1970: 1_000_000)
        try FileManager.default.setAttributes([.modificationDate: timestamp], ofItemAtPath: manifest.path)
        _ = try package.regenerate(in: directory)
        #expect(
            try manifest.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate
                == timestamp)
        var update = package.system
        update.set(.color(.white), for: .textPrimary, in: .darkHigh)
        let changed = DesignPackage(system: update, name: "Atlas")
        _ = try changed.regenerate(in: directory)
        for (path, data) in try changed.files() {
            #expect(try Data(contentsOf: root.appending(path: path)) == data)
        }
        _ = try package.regenerate(in: directory)
        #expect(
            !FileManager.default.fileExists(
                atPath: root.appending(
                    path: "Sources/Atlas/Resources/Colors.xcassets/Text/TextPrimary.colorset"
                ).path))
        #expect(try String(contentsOf: custom, encoding: .utf8) == "// mine")
    }

    @Test func conflictsProtectDeveloperFilesEvenWhenExportIsUnchanged() throws {
        let root = try create()
        defer { try? FileManager.default.removeItem(at: directory) }
        let target = root.appending(path: "Sources/Atlas/Theme.swift")
        let original = try Data(contentsOf: target)
        try Data("modified".utf8).write(to: target)
        #expect(throws: PackageConflict.self) { try package.regenerate(in: directory) }
        #expect(try String(contentsOf: target, encoding: .utf8) == "modified")
        let outside = directory.appending(path: "External.swift")
        try original.write(to: outside)
        try FileManager.default.removeItem(at: target)
        try FileManager.default.createSymbolicLink(at: target, withDestinationURL: outside)
        #expect(throws: PackageConflict.self) { try package.regenerate(in: directory) }
        #expect(try Data(contentsOf: outside) == original)
    }

    @Test func untrustedManifestCannotClaimPaths() throws {
        let root = try create()
        defer { try? FileManager.default.removeItem(at: directory) }
        let manifest = root.appending(path: "ChromaManifest.json")
        let raw = try String(contentsOf: manifest, encoding: .utf8)
        let forged = raw.replacingOccurrences(of: "README.md", with: "../README.md")
        try Data(forged.utf8).write(to: manifest)
        #expect(throws: PackageConflict.self) { try package.regenerate(in: directory) }
        #expect(try Data(contentsOf: manifest) == Data(forged.utf8))
    }
    @Test func failedInstallationRestoresEachOriginal() throws {
        let root = try create()
        defer { try? FileManager.default.removeItem(at: directory) }
        let updated = DesignPackage(
            system: DesignSystem(foundations: BrandFoundations(primary: .black)), name: "Atlas")
        var writes = 0
        do {
            _ = try updated.regenerate(in: directory) { source, destination in
                writes += 1
                if writes == 3 { throw CocoaError(.fileWriteOutOfSpace) }
                try FileManager.default.moveItem(at: source, to: destination)
            }
            Issue.record("Installation unexpectedly succeeded")
        } catch CocoaError.fileWriteOutOfSpace {}
        #expect(writes == 3)
        for (path, bytes) in try package.files() {
            #expect(try Data(contentsOf: root.appending(path: path)) == bytes)
        }
    }
}
