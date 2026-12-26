import ChromaCore
import Foundation
import Testing

@testable import Chroma

@Test
func exportedValuesPreserveOrderAndPrecision() throws {
    let css = try PaletteExport(palette: .sample, format: .css, prefix: "Ocean").render()
    #expect(css.contains("--Ocean-01: #193859;"))
    #expect(css.contains("--Ocean-05: #E77556;"))
    let swift = try PaletteExport(palette: .sample, format: .swift, prefix: "Ocean").render()
    #expect(swift.contains("enum OceanPalette"))
    #expect(swift.contains("red: 25 / 255.0"))
    let json = try PaletteExport(palette: .sample, format: .json, prefix: "Ocean").render()
    let tokens = try #require(JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
    #expect(tokens.count == 5)
    let token = try #require(tokens["Ocean02"] as? [String: Any])
    let value = try #require(token["$value"] as? [String: Any])
    #expect(value["hex"] as? String == "#277D87")
    #expect(!PaletteExport(palette: .sample, format: .swift, prefix: "../Unsafe").isValid)
}

@Test
func assetCatalogNeverOverwritesExistingWork() throws {
    let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let export = PaletteExport(palette: .sample, format: .catalog, prefix: "Ocean")
    try export.writeCatalog(in: folder)
    let path = folder.appending(path: "Ocean.xcassets/Ocean01.colorset/Contents.json")
    let data = try Data(contentsOf: path)
    let contents = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
    #expect(contents["colors"] != nil)
    #expect(throws: (any Error).self) { try export.writeCatalog(in: folder) }
    let after = try Data(contentsOf: path)
    #expect(after == data)
}
