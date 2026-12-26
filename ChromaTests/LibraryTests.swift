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
