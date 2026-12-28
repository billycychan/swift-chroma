import ChromaCore
import Foundation
import Testing

@testable import Chroma

struct DesignPackageTests {
    private let system = DesignSystem(foundations: BrandFoundations(primary: Palette.sample.colors[3]))
    private let sources = "Sources/SummitTheme"
    private let catalog = "Sources/SummitTheme/Resources/Colors.xcassets"

    @Test(arguments: [
        "", "../App", "☀️", "Foo\nBar", "3Color", "SwiftUI", "AppKit", "Theme", "Self",
        String(repeating: "A", count: 41),
    ])
    func rejectsInvalidModuleNames(_ name: String) {
        let package = DesignPackage(system: system, name: name)
        #expect(!package.isValid)
        #expect(DesignPackage.nameIssue(name) != nil)
        #expect(throws: CocoaError.self) { try package.files() }
    }

    @Test func setupUsesTheExportedModuleAndPublicActionColors() throws {
        let package = DesignPackage(system: system, name: "Acorn2")
        let files = try package.files()
        #expect(DesignPackage.nameIssue(package.name) == nil)
        #expect(package.quickPreview.hasPrefix("import SwiftUI\nimport Acorn2\n\n#Preview"))
        #expect(package.quickPreview.contains(".foregroundStyle(Theme.action.onPrimary)"))
        #expect(package.quickPreview.contains(".background(Theme.action.primary, in: .capsule)"))
        #expect(try text("README.md", in: files).contains(package.quickPreview))
        #expect(try text("Sources/Acorn2/Theme.swift", in: files).contains("public var onPrimary: Color"))
    }

    @Test
    func stablePackageIncludesOnlyResolvedAssetsAndDocumentsEveryToken() throws {
        let package = DesignPackage(system: system, name: "SummitTheme")
        let files = try package.files()
        #expect(files == (try package.files()))
        let swift = try text("\(sources)/Theme.swift", in: files)
        #expect(swift.contains("Color(\"BrandPrimary\", bundle: .module)"))
        #expect(swift.contains("Color(NativeTheme.text.primary)"))
        #expect(try text("Package.swift", in: files).contains(".process(\"Resources\")"))
        #expect(try text("Documentation/ThemePreview.swift", in: files).contains("import SummitTheme"))
        let usage = try text("Documentation/ColorUsage.md", in: files)
        let mappings = try text("\(sources)/Theme+AppKit.swift", in: files)
        let uiKit = try text("\(sources)/Theme+UIKit.swift", in: files)
        for token in Token.allCases {
            #expect(usage.contains("Theme." + token.rawValue))
            let name = package.assetName(token)
            let path = "\(catalog)/\(token.group.capitalized)/\(name).colorset/Contents.json"
            if system.supportsSystem(token) {
                #expect(files[path] == nil)
                let mapping = try #require(token.platformNames)
                #expect(mappings.contains(".\(mapping.appKit.rawValue) }"))
                #expect(uiKit.contains(".\(mapping.uiKit) }"))
            } else {
                let contents = try metadata(path, in: files)
                let colors = try #require(contents["colors"] as? [[String: Any]])
                try #require(colors.count == 4)
                for (appearance, item) in zip(Appearance.allCases, colors) {
                    var expected: [[String: String]] = []
                    if appearance.isDark { expected.append(["appearance": "luminosity", "value": "dark"]) }
                    if appearance.isHigh { expected.append(["appearance": "contrast", "value": "high"]) }
                    #expect((item["appearances"] as? [[String: String]] ?? []) == expected)
                    let color = try #require(item["color"] as? [String: Any])
                    let channels = try #require(color["components"] as? [String: String])
                    let rgb = system.preview(token, appearance)
                    #expect(channels["red"] == String(Double(rgb.red) / 255))
                    #expect(channels["green"] == String(Double(rgb.green) / 255))
                    #expect(channels["blue"] == String(Double(rgb.blue) / 255))
                }
            }
        }
    }

    @Test
    func systemRoleWithOneCustomAppearanceKeepsNativeReferences() throws {
        var edited = system
        edited.set(.color(.white), for: .textPrimary, in: .darkHigh)
        let files = try DesignPackage(system: edited, name: "SummitTheme").files()
        let asset = try metadata("\(catalog)/Text/TextPrimary.colorset/Contents.json", in: files)
        let colors = try #require(asset["colors"] as? [[String: Any]])
        try #require(colors.count == 2)
        #expect(colors[0]["appearances"] == nil)
        #expect((colors[1]["appearances"] as? [[String: String]])?.count == 2)
        let properties = try #require(asset["properties"] as? [String: [String: String]])
        #expect(properties["userInfo"]?["ChromaSystemAppearances"] == "light,dark,lightHigh")
        for file in ["Theme+AppKit", "Theme+UIKit"] {
            let source = try text("\(sources)/\(file).swift", in: files)
            #expect(source.contains("adaptive(asset(\"TextPrimary\")"))
            #expect(source.contains("[.light, .dark, .lightHigh]"))
        }
    }

    @Test
    func reportLabelsPreviewAndExactResultsAndGroupsLowContrast() throws {
        var edited = system
        edited.set(.color(.white), for: .actionPrimary, in: .light)
        edited.set(.color(.white), for: .actionOnPrimary, in: .light)
        let files = try DesignPackage(system: edited, name: "SummitTheme").files()
        let report = try text("Documentation/ContrastReport.md", in: files)
        #expect(report.contains("152 checks · 8 exact · 144 preview estimates · 0 unavailable"))
        #expect(report.contains("`action.onPrimary` · 1 below target"))
        #expect(report.contains("| Exact | 1.00∶1 | Below target |"))
        #expect(report.contains("| Preview estimate | 21.00∶1 | Meets target |"))
        #expect(!report.contains("Verify on device"))
    }

    private func text(_ path: String, in files: [String: Data]) throws -> String {
        String(decoding: try #require(files[path]), as: UTF8.self)
    }

    private func metadata(_ path: String, in files: [String: Data]) throws -> [String: Any] {
        let data = try #require(files[path])
        return try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
    }
}

extension DesignPackageTests {
    @Test
    func stagesAnIndependentPackageWithoutReplacingWork() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: folder) }
        let package = DesignPackage(system: system, name: "SummitTheme")
        let destination = try package.create(in: folder)
        let source = try String(
            contentsOf: destination.appending(path: "\(sources)/Theme.swift"), encoding: .utf8)
        for level in TonalScale.levels { #expect(source.contains("tone\(level): Color")) }
        for family in BrandFamily.allCases { #expect(source.contains("let \(family.rawValue) = ")) }
        #expect(throws: (any Error).self) { try package.create(in: folder) }
        #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path) == ["SummitTheme"])
    }
}
