import ChromaCore
import Foundation

/// The destination and file replacement policy belong to the caller.
/// All paths below are relative to the Swift package's root.
struct DesignPackage: Sendable {
    let system: DesignSystem
    let name: String

    var isValid: Bool { Self.nameIssue(name) == nil }

    static func nameIssue(_ name: String) -> String? {
        guard !name.isEmpty else { return "Enter a package name." }
        guard name.count <= 40 else { return "Use 40 characters or fewer." }
        guard name.firstMatch(of: /^[A-Z]/) != nil else {
            return "Start with an uppercase English letter, as in SummitTheme."
        }
        guard name.wholeMatch(of: /[A-Za-z0-9]+/) != nil else {
            return "Use English letters and digits only, without spaces."
        }
        switch name {
        case "Self", "Any", "Type", "Protocol", "Swift", "SwiftUI", "AppKit", "UIKit", "Foundation",
            "Theme", "NativeTheme", "PackageDescription", "Package", "CoreGraphics", "Testing",
            "XCTest", "Darwin", "Combine":
            return "\(name) is reserved. Try SummitTheme."
        default: return nil
        }
    }

    func generatedFiles() throws -> [String: Data] {
        guard isValid else { throw CocoaError(.fileWriteInvalidFileName) }
        let sources = "Sources/\(name)"
        let catalog = "\(sources)/Resources/Colors.xcassets"
        let info: [String: Any] = ["version": 1, "author": "xcode"]
        let metadata = try json(["info": info])
        var output = [
            "Package.swift": Data(manifest.utf8),
            "README.md": Data(readme.utf8),
            "Documentation/ColorUsage.md": Data(usage.utf8),
            "Documentation/ContrastReport.md": Data(contrastReport.utf8),
            "Documentation/ThemePreview.swift": Data(previewSource.utf8),
            "\(sources)/Theme.swift": Data(swiftUISource.utf8),
            "\(sources)/Theme+UIKit.swift": Data(try platformSource(isMac: false).utf8),
            "\(sources)/Theme+AppKit.swift": Data(try platformSource(isMac: true).utf8),
            "\(catalog)/Contents.json": metadata,
        ]

        for token in Token.allCases {
            let references = systemReferences(token)
            guard references.count < Appearance.allCases.count else { continue }
            let group = "\(catalog)/\(token.group.capitalized)"
            output["\(group)/Contents.json"] = metadata

            // A named asset must have an unconditional Any entry. In a partially
            // overridden role, a native dynamic provider owns all system variants.
            let variants: [[String: Any]] = Appearance.allCases.compactMap { mode in
                guard case .color(let color) = system[token, mode] else { return nil }
                return variant(color, mode)
            }
            var colors = variants
            if references.contains(.light), let first = variants.first {
                var fallback = first
                fallback.removeValue(forKey: "appearances")
                colors.insert(fallback, at: 0)
            }
            var contents: [String: Any] = ["info": info, "colors": colors]
            if !references.isEmpty {
                contents["properties"] = [
                    "userInfo": ["ChromaSystemAppearances": references.map(\.rawValue).joined(separator: ",")]
                ]
            }
            output["\(group)/\(assetName(token)).colorset/Contents.json"] = try json(contents)
        }
        return output
    }

    func systemReferences(_ token: Token) -> [Appearance] {
        Appearance.allCases.filter { system[token, $0] == .system }
    }

    func assetName(_ token: Token) -> String {
        token.group.capitalized + token.name.prefix(1).uppercased() + token.name.dropFirst()
    }

    private func json(_ object: [String: Any]) throws -> Data {
        try JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys])
    }

    private func variant(_ color: RGB, _ mode: Appearance) -> [String: Any] {
        let components = [
            "red": String(Double(color.red) / 255), "green": String(Double(color.green) / 255),
            "blue": String(Double(color.blue) / 255), "alpha": "1.000",
        ]
        let value: [String: Any] = ["color-space": "srgb", "components": components]
        var item: [String: Any] = ["idiom": "universal", "color": value]
        var traits: [[String: String]] = []
        if mode.isDark { traits.append(["appearance": "luminosity", "value": "dark"]) }
        if mode.isHigh { traits.append(["appearance": "contrast", "value": "high"]) }
        if !traits.isEmpty { item["appearances"] = traits }
        return item
    }

    private var manifest: String {
        """
        // swift-tools-version: 6.0

        import PackageDescription

        let package = Package(
            name: "\(name)",
            platforms: [.iOS(.v17), .macOS(.v14)],
            products: [.library(name: "\(name)", targets: ["\(name)"])],
            targets: [
                .target(name: "\(name)", resources: [.process("Resources")])
            ]
        )

        """
    }
}
