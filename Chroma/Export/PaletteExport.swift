import ChromaCore
import Foundation

struct PaletteExport {
    enum Format: String, CaseIterable {
        case swift = "Standalone SwiftUI"
        case catalog = "Xcode assets"
        case css = "CSS"
        case json = "JSON tokens"

        var fileExtension: String {
            switch self {
            case .css: "css"
            case .swift: "swift"
            case .json: "json"
            case .catalog: "xcassets"
            }
        }
    }

    struct Entry: Identifiable {
        let key: String
        let name: String
        let light: RGB
        let dark: RGB?

        var id: String { key }

        var cssKey: String {
            if dark == nil { return String(key.suffix(2)) }
            return key.map { $0.isUppercase ? "-\($0.lowercased())" : String($0) }.joined()
        }
    }

    let format: Format
    let prefix: String
    let entries: [Entry]
    let isTheme: Bool

    init(palette: Palette, format: Format, prefix: String) {
        self.format = format
        self.prefix = prefix
        isTheme = false
        entries = palette.colors.enumerated().map { i, color in
            Entry(key: "color0\(i + 1)", name: "\(prefix)0\(i + 1)", light: color, dark: nil)
        }
    }

    init(theme: InterfaceTheme, format: Format, prefix: String) {
        self.format = format
        self.prefix = prefix
        isTheme = true
        entries = ThemeRole.allCases.map { role in
            let key = role.rawValue
            let name = prefix + key.prefix(1).uppercased() + key.dropFirst()
            return Entry(key: key, name: name, light: theme[role, dark: false], dark: theme[role, dark: true])
        }
    }

    var scopeNotice: String? {
        guard isTheme else { return nil }
        return """
            Only \(entries.count) of \(Token.allCases.count) roles in standard Light and Dark. No increased-contrast variants. \
            System colors become fixed sRGB samples. Choose Export Swift Package for the full adaptive theme.
            """
    }

    var filename: String { prefix + "." + format.fileExtension }
    var namespace: String { prefix + (isTheme ? "Theme" : "Palette") }

    var isValid: Bool { Self.validPrefix(prefix) }

    static func validPrefix(_ prefix: String) -> Bool {
        prefix.wholeMatch(of: /[A-Za-z][A-Za-z0-9]{0,39}/) != nil
    }

    /// Catalog references require the saved assets. Other snippets are the file contents.
    func copySnippet() throws -> (title: String, text: String) {
        switch format {
        case .catalog: ("Copy Asset References", try swiftSource())
        case .swift: ("Copy SwiftUI", try render())
        case .css: ("Copy CSS", try render())
        case .json: ("Copy JSON", try render())
        }
    }

    func render() throws -> String {
        guard isValid else { throw CocoaError(.fileWriteInvalidFileName) }
        switch format {
        case .css:
            let light = entries.map { "  --\(prefix)-\($0.cssKey): \($0.light.hex);" }
            var css = ":root {\n" + light.joined(separator: "\n") + "\n}\n"
            if isTheme {
                let dark = entries.compactMap { entry in
                    entry.dark.map { "    --\(prefix)-\(entry.cssKey): \($0.hex);" }
                }
                css += "\n@media (prefers-color-scheme: dark) {\n  :root {\n"
                css += dark.joined(separator: "\n") + "\n  }\n}\n"
            }
            return css
        case .swift:
            return try swiftSource()
        case .json:
            return try jsonTokens()
        case .catalog:
            return filename + "\n"
                + entries.map { entry in
                    let dark = entry.dark.map { "  \($0.hex)" } ?? ""
                    return "    \(entry.name).colorset    \(entry.light.hex)\(dark)"
                }.joined(separator: "\n")
        }
    }

    private func jsonTokens() throws -> String {
        func token(_ color: RGB) -> [String: Any] {
            let components = [color.red, color.green, color.blue].map { Double($0) / 255 }
            let value: [String: Any] = ["colorSpace": "srgb", "components": components, "hex": color.hex]
            return ["$type": "color", "$value": value]
        }
        var light: [String: Any] = [:]
        var dark: [String: Any] = [:]
        for entry in entries {
            light[entry.name] = token(entry.light)
            if let color = entry.dark { dark[entry.name] = token(color) }
        }
        let tokens: [String: Any] = isTheme ? ["light": light, "dark": dark] : light
        let data = try JSONSerialization.data(withJSONObject: tokens, options: [.prettyPrinted, .sortedKeys])
        return String(decoding: data, as: UTF8.self) + "\n"
    }

    func writeCatalog(in directory: URL) throws {
        guard isValid else { throw CocoaError(.fileWriteInvalidFileName) }
        let manager = FileManager.default
        let destination = directory.appending(path: filename, directoryHint: .isDirectory)
        let temporary = directory.appending(path: ".chroma-\(UUID())", directoryHint: .isDirectory)
        try manager.createDirectory(at: temporary, withIntermediateDirectories: false)
        defer { try? manager.removeItem(at: temporary) }
        let info: [String: Any] = ["author": "xcode", "version": 1]
        func write(_ json: [String: Any], to directory: URL) throws {
            let data = try JSONSerialization.data(
                withJSONObject: json, options: [.prettyPrinted, .sortedKeys])
            try data.write(to: directory.appending(path: "Contents.json"))
        }
        try write(["info": info], to: temporary)
        for entry in entries {
            let folder = temporary.appending(path: entry.name + ".colorset", directoryHint: .isDirectory)
            try manager.createDirectory(at: folder, withIntermediateDirectories: false)
            var variants = [asset(entry.light)]
            if let dark = entry.dark {
                var variant = asset(dark)
                variant["appearances"] = [["appearance": "luminosity", "value": "dark"]]
                variants.append(variant)
            }
            try write(["colors": variants, "info": info], to: folder)
        }
        // A move fails if a catalog with the same name already exists.
        try manager.moveItem(at: temporary, to: destination)
    }

    private func asset(_ color: RGB) -> [String: Any] {
        let components = [
            "red": String(Double(color.red) / 255), "green": String(Double(color.green) / 255),
            "blue": String(Double(color.blue) / 255), "alpha": "1.000",
        ]
        let space: [String: Any] = ["color-space": "srgb", "components": components]
        return ["idiom": "universal", "color": space]
    }
}
