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

private func editedTheme() -> InterfaceTheme {
    var theme = InterfaceTheme(palette: .sample)
    theme[.accent, dark: false] = RGB(red: 17, green: 34, blue: 51)
    theme[.accent, dark: true] = RGB(red: 170, green: 187, blue: 204)
    return theme
}

@Test
func themeExportsKeepEditedColorsAndRoleNames() throws {
    let theme = editedTheme()
    let css = try PaletteExport(theme: theme, format: .css, prefix: "Ocean").render()
    let rules = css.components(separatedBy: "@media (prefers-color-scheme: dark)")
    try #require(rules.count == 2)
    #expect(rules[0].contains("--Ocean-accent: #112233;"))
    #expect(rules[1].contains("--Ocean-accent: #AABBCC;"))
    #expect(rules.allSatisfy { $0.contains("--Ocean-on-accent:") && $0.contains("--Ocean-primary-text:") })

    let swift = try PaletteExport(theme: theme, format: .swift, prefix: "Ocean").render()
    #expect(swift.contains("enum OceanTheme"))
    #expect(swift.contains("static let accent = Color(Pair("))
    #expect(swift.contains("light: Color(.sRGB, red: 17 / 255.0"))
    #expect(swift.contains("dark: Color(.sRGB, red: 170 / 255.0"))
    #expect(swift.contains("environment.colorScheme == .dark ? dark : light"))

    let json = try PaletteExport(theme: theme, format: .json, prefix: "Ocean").render()
    let groups = try #require(JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
    for (appearance, hex) in [("light", "#112233"), ("dark", "#AABBCC")] {
        let tokens = try #require(groups[appearance] as? [String: Any])
        #expect(tokens.count == ThemeRole.allCases.count)
        let token = try #require(tokens["OceanAccent"] as? [String: Any])
        let value = try #require(token["$value"] as? [String: Any])
        #expect(value["hex"] as? String == hex)
    }
}

@Test
func themeCatalogPairsAnyAndDarkUnderOneAssetName() throws {
    let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }

    let export = PaletteExport(theme: editedTheme(), format: .catalog, prefix: "Ocean")
    try export.writeCatalog(in: folder)
    let source = try export.swiftSource()
    #expect(source.contains("static let accent = Color(\"OceanAccent\")"))
    for entry in export.entries {
        let path = folder.appending(path: "Ocean.xcassets/\(entry.name).colorset/Contents.json")
        let data = try Data(contentsOf: path)
        let contents = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let variants = try #require(contents["colors"] as? [[String: Any]])
        try #require(variants.count == 2)
        #expect(variants[0]["appearances"] == nil)
        let appearances = try #require(variants[1]["appearances"] as? [[String: String]])
        #expect(appearances == [["appearance": "luminosity", "value": "dark"]])
        let dark = try #require(entry.dark)
        for (variant, expected) in zip(variants, [entry.light, dark]) {
            #expect(variant["idiom"] as? String == "universal")
            let color = try #require(variant["color"] as? [String: Any])
            #expect(color["color-space"] as? String == "srgb")
            let channels = try #require(color["components"] as? [String: String])
            #expect(channels["red"] == String(Double(expected.red) / 255))
            #expect(channels["green"] == String(Double(expected.green) / 255))
            #expect(channels["blue"] == String(Double(expected.blue) / 255))
        }
    }

    let unsafe = PaletteExport(theme: editedTheme(), format: .catalog, prefix: "../Unsafe")
    #expect(throws: CocoaError.self) { try unsafe.render() }
    #expect(throws: CocoaError.self) { try unsafe.swiftSource() }
    #expect(throws: CocoaError.self) { try unsafe.writeCatalog(in: folder) }
}

@Test(arguments: PaletteExport.Format.allCases)
func onlyThemeSnippetsDiscloseReducedCoverage(_ format: PaletteExport.Format) throws {
    var system = DesignSystem(palette: .sample)
    let original = PaletteExport(theme: system.sampleTheme, format: format, prefix: "Ocean")
    let notice = try #require(original.scopeNotice)
    #expect(notice.contains("5 of 46 roles in standard Light and Dark"))
    #expect(notice.contains("No increased-contrast variants"))
    #expect(notice.contains("fixed sRGB samples"))
    #expect(notice.contains("Export Design System"))
    #expect(PaletteExport(palette: .sample, format: format, prefix: "Ocean").scopeNotice == nil)

    system.set(.color(.white), for: .textPrimary, in: .lightHigh)
    system.set(.color(.black), for: .statusError, in: .dark)
    let edited = PaletteExport(theme: system.sampleTheme, format: format, prefix: "Ocean")
    #expect(try edited.render() == original.render())
}

@Test(arguments: [ExportScope.theme, .palette])
func copyActionsDistinguishCatalogReferencesFromStandaloneFiles(_ scope: ExportScope) throws {
    let system = DesignSystem(palette: .sample)
    for format in PaletteExport.Format.allCases {
        let output = try #require(scope.snippet(for: system, format: format, prefix: "Ocean"))
        let snippet = try output.copySnippet()
        if format != .catalog {
            #expect(try output.render() == snippet.text)
        }
        switch format {
        case .catalog:
            #expect(snippet.title == "Copy Asset References")
            for entry in output.entries {
                #expect(snippet.text.contains("Color(\"\(entry.name)\")"))
            }
        case .swift:
            #expect(snippet.title == "Copy SwiftUI")
            #expect(snippet.text.contains("Color(.sRGB"))
            #expect(!snippet.text.contains("Color(\"Ocean"))
        case .css: #expect(snippet.title == "Copy CSS")
        case .json: #expect(snippet.title == "Copy JSON")
        }
        let invalid = try #require(scope.snippet(for: system, format: format, prefix: "../Unsafe"))
        #expect(throws: CocoaError.self) { try invalid.copySnippet() }
    }
}

@Test func exportScopeSelectsOnlyTheRequestedRepresentation() throws {
    var system = DesignSystem(palette: .sample)
    system.set(.color(.black), for: .surfaceCard, in: .dark)
    #expect(ExportScope.package.snippet(for: system, format: .catalog, prefix: "Demo") == nil)
    let theme = try #require(ExportScope.theme.snippet(for: system, format: .json, prefix: "Demo"))
    #expect(theme.entries.first { $0.key == "surface" }?.dark == .black)
    let palette = try #require(ExportScope.palette.snippet(for: system, format: .css, prefix: "Demo"))
    #expect(palette.entries.map(\.light) == Palette.sample.colors)
    #expect(palette.entries.allSatisfy { $0.dark == nil })
}
