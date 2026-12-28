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

    @Test func onlyThePickerCanCreateAndItCanReopenThePackageItself() async throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: directory) }
        await #expect(throws: PackageConflict.self) {
            try await package.export(to: directory, fromPicker: false)
        }
        let created = try await package.export(to: directory, fromPicker: true)
        #expect(created.result == .created)
        let folder = directory.appending(path: package.name, directoryHint: .isDirectory)
        let opened = try await package.export(to: folder, fromPicker: true)
        #expect(opened.result == .unchanged)
        #expect(opened.directory.path == directory.path)
        let other = DesignPackage(system: package.system, name: "Other")
        await #expect(throws: PackageConflict.self) { try await other.export(to: folder, fromPicker: true) }
        #expect(!FileManager.default.fileExists(atPath: folder.appending(path: "Other").path))
    }

    @Test func choosingAnExistingDestinationWaitsForConfirmationAndRechecksEdits() async throws {
        let root = try create()
        defer { try? FileManager.default.removeItem(at: directory) }
        var edited = package.system
        edited.set(.color(.white), for: .actionPrimary, in: .dark)
        let changed = DesignPackage(system: edited, name: package.name)
        let manifest = root.appending(path: "ChromaManifest.json")
        let original = try Data(contentsOf: manifest)
        let pending = try await changed.export(to: directory, fromPicker: true)
        guard case .needsConfirmation(let review) = pending.result else {
            Issue.record("Missing review")
            return
        }
        #expect(try Data(contentsOf: manifest) == original)
        let source = root.appending(path: "Sources/Atlas/Theme.swift")
        let bytes = try Data(contentsOf: source)
        try Data("// mine".utf8).write(to: source)
        await #expect(throws: PackageConflict.self) {
            try await changed.export(to: pending.directory, fromPicker: false, confirming: review)
        }
        #expect(try String(contentsOf: source, encoding: .utf8) == "// mine")
        try bytes.write(to: source)
        let updated = try await changed.export(to: pending.directory, fromPicker: false, confirming: review)
        #expect(updated.result == .updated)
        let unchanged = try await changed.export(to: pending.directory, fromPicker: false)
        #expect(unchanged.result == .unchanged)
    }

    @Test func selectingAnUnownedFolderNeverCreatesANestedPackage() async throws {
        let folder = directory.appending(path: package.name, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        for selection in [directory, folder] {
            await #expect(throws: PackageConflict.self) {
                try await package.export(to: selection, fromPicker: true)
            }
        }
        #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path).isEmpty)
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

struct PackageReviewTests {
    @Test func reviewShowsDerivedChangesAndProtectsBothVersions() async throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: directory) }
        var system = DesignSystem(foundations: BrandFoundations(primary: try #require(RGB(hex: "236455"))))
        let original = DesignPackage(system: system, name: "SummitTheme")
        let root = try original.create(in: directory)
        let manifest = root.appending(path: "ChromaManifest.json")
        let before = try Data(contentsOf: manifest)
        system.set(.color(try #require(RGB(hex: "FFD25A"))), for: .actionPrimary, in: .light)
        system.set(.color(.white), for: .textPrimary, in: .darkHigh)
        let draft = DesignPackage(system: system, name: original.name)
        let pending = try await draft.export(to: directory, fromPicker: false)
        guard case .needsConfirmation(let review) = pending.result else {
            Issue.record("Expected review for the current package")
            return
        }
        #expect(review.changes.map(\.token) == [.textPrimary, .actionPrimary, .actionOnPrimary])
        #expect(review.changes.first?.before == .system)
        #expect(review.changes.first?.appearance == .darkHigh)
        #expect(review.changes.last?.before == .color(.white))
        #expect(review.changes.last?.after == .color(.black))
        #expect(review.paths.contains("Documentation/ContrastReport.md"))
        #expect(try Data(contentsOf: manifest) == before)
        system.set(.color(.white), for: .actionPrimary, in: .dark)
        let other = DesignPackage(system: system, name: original.name)
        await #expect(throws: PackageConflict.self) {
            try await other.export(to: directory, fromPicker: false, confirming: review)
        }
        _ = try other.regenerate(in: directory)
        let latest = try Data(contentsOf: manifest)
        await #expect(throws: PackageConflict.self) {
            try await draft.export(to: directory, fromPicker: false, confirming: review)
        }
        #expect(try Data(contentsOf: manifest) == latest)
    }

    @Test @MainActor func rememberedPackagesStayLocalAndCanBeForgotten() throws {
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let directory = FileManager.default.temporaryDirectory.appending(path: suite)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = PackageBookmarks(defaults: defaults)
        let model = StudioModel(provider: ApplePaletteProvider())
        #expect(model.snapshot.project?.options.packageID == nil)
        let folder = directory.appending(path: model.options.module, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let id = try store.remember(folder)
        model.options.packageID = id
        let encoded = try JSONEncoder().encode(model.snapshot)
        let saved = try JSONDecoder().decode(SavedPalette.self, from: encoded)
        #expect(saved.project?.options.packageID == id)
        #expect(!String(decoding: encoded, as: UTF8.self).contains(suite))
        let restored = PackageBookmarks(defaults: defaults)
        let entry = try #require(restored.entries.first)
        #expect(entry.id == id)
        #expect(try restored.open(entry).folder.standardizedFileURL.path == folder.standardizedFileURL.path)
        restored.forget(id)
        #expect(PackageBookmarks(defaults: defaults).entries.isEmpty)
        #expect(FileManager.default.fileExists(atPath: folder.path))
    }
}
