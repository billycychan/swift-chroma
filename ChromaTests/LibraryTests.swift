import ChromaCore
import Foundation
import Testing

@testable import Chroma

@MainActor
@Test
func libraryRoundTripsWithoutTouchingUserFiles() throws {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: directory) }
    let library = PaletteLibrary(directory: directory)
    library.read()
    #expect(library.loadError == nil)
    var entry = SavedPalette(name: "Coast", palette: .sample)
    try library.save(entry)
    entry.favorite = true
    entry.collection = "Travel"
    try library.save(entry)
    let reopened = PaletteLibrary(directory: directory)
    reopened.read()
    #expect(reopened.items == [entry])
    #expect(reopened.items.first?.palette == .sample)
    try reopened.remove(entry)
    library.read()
    #expect(library.items.isEmpty)
    let url = directory.appending(path: "Palettes.json")
    let bad = Data("invalid".utf8)
    try bad.write(to: url)
    library.read()
    #expect(library.loadError != nil)
    #expect(throws: CocoaError.self) { try library.save(entry) }
    let data = try Data(contentsOf: url)
    #expect(data == bad)
}

@MainActor
@Test
func libraryCombinesCollectionAndColorSearchWithFavoritesAcrossVersions() throws {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: directory) }
    let library = PaletteLibrary(directory: directory)
    var legacy = SavedPalette(name: "Coast", palette: .sample)
    legacy.collection = "Travel"
    legacy.favorite = true
    try library.save(legacy)
    var project = SavedPalette(name: "Old Coast", system: DesignSystem(palette: .sample))
    project.collection = "Travel"
    try library.save(project)
    try library.save(SavedPalette(name: "Coast", palette: .sample))
    library.read()
    let before = library.items
    #expect(library.matching(" travel  COAST\n#277d87 ", favoritesOnly: false) == [project, legacy])
    #expect(library.matching("Coast Travel", favoritesOnly: true) == [legacy])
    #expect(library.matching("Travel ChromaTheme", favoritesOnly: false) == [project])
    #expect(library.matching("Travel ChromaTheme", favoritesOnly: true).isEmpty)
    #expect(library.matching("   ", favoritesOnly: false) == before)
    #expect(library.items == before)
}

@MainActor
@Test
func savingBothAppearancesPreservesLegacyPalettes() throws {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: directory) }
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    let url = directory.appending(path: "Palettes.json")
    let legacy = """
        {"version":1,"palettes":[{
            "id":"78B762A3-33ED-43C3-A214-C26783A90DDE",
            "name":"Old Coast","favorite":true,"collection":"Travel",
            "colors":["#193859","#277D87","#86C5B2","#F9CE82","#E77556"]
        }]}
        """
    try Data(legacy.utf8).write(to: url)
    let library = PaletteLibrary(directory: directory)
    library.read()
    let legacyItem = try #require(library.items.first)
    #expect(legacyItem.palette == .sample)
    #expect(legacyItem.theme == nil)
    #expect(legacyItem.matches("travel"))
    #expect(legacyItem.matches("277d87"))

    var theme = InterfaceTheme(palette: .sample)
    theme[.accent, dark: false] = RGB(red: 42, green: 33, blue: 55)
    theme[.primaryText, dark: true] = RGB(red: 147, green: 254, blue: 122)
    var entry = SavedPalette(name: "Dusk", palette: .sample, theme: theme)
    try library.save(entry)
    entry.name = "Dusk at Sea"
    entry.favorite = true
    try library.save(entry)

    let file = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any]
    #expect(file?["version"] as? Int == 2)
    let reopened = PaletteLibrary(directory: directory)
    reopened.read()
    #expect(reopened.loadError == nil)
    #expect(reopened.items == [entry, legacyItem])
    let saved = try #require(reopened.items.first)
    #expect(saved.theme == theme)
    #expect(saved.matches("at sea"))
    #expect(saved.matches("#2a2137"))
    #expect(saved.matches("93fe7a"))
    #expect(!saved.matches("travel"))
}

@MainActor
@Test
func invalidSavedAppearanceProtectsLibraryFromWrites() throws {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: directory) }
    let library = PaletteLibrary(directory: directory)
    library.read()
    var theme = InterfaceTheme(palette: .sample)
    theme[.onAccent, dark: true] = RGB(red: 222, green: 15, blue: 241)
    let item = SavedPalette(name: "Storm", palette: .sample, theme: theme)
    try library.save(item)
    let url = directory.appending(path: "Palettes.json")
    let valid = try String(contentsOf: url, encoding: .utf8)
    let bad = Data(valid.replacingOccurrences(of: "#DE0FF1", with: "#ZZ0FF1").utf8)
    try bad.write(to: url)
    library.read()
    #expect(library.loadError != nil)
    #expect(throws: CocoaError.self) { try library.remove(item) }
    let protected = try Data(contentsOf: url)
    #expect(protected == bad)

    try Data(valid.utf8).write(to: url)
    library.read()
    #expect(library.loadError == nil)
    try library.remove(item)
    #expect(library.items.isEmpty)
}
