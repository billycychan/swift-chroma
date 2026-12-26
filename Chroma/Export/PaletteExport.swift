import ChromaCore
import Foundation

struct PaletteExport {
    enum Format: String, CaseIterable {
        case css = "CSS"
        case swift = "SwiftUI"
        case json = "JSON tokens"
        case catalog = "Xcode assets"

        var fileExtension: String {
            switch self {
            case .css: "css"
            case .swift: "swift"
            case .json: "json"
            case .catalog: "xcassets"
            }
        }
    }

    let palette: Palette
    let format: Format
    let prefix: String

    var filename: String { prefix + "." + format.fileExtension }

    var isValid: Bool {
        prefix.wholeMatch(of: /[A-Za-z][A-Za-z0-9]{0,39}/) != nil
    }

    private func name(_ index: Int) -> String { "\(prefix)0\(index + 1)" }

    func render() throws -> String {
        let entries = palette.colors.enumerated()
        switch format {
        case .css:
            let lines = entries.map { "  --\(prefix)-0\($0.offset + 1): \($0.element.hex);" }
            return ":root {\n" + lines.joined(separator: "\n") + "\n}\n"
        case .swift:
            let lines = entries.map { i, c in
                "    static let color0\(i + 1) = Color(.sRGB, red: \(c.red) / 255.0, green: \(c.green) / 255.0, blue: \(c.blue) / 255.0)"
            }
            return "import SwiftUI\n\nenum \(prefix)Palette {\n" + lines.joined(separator: "\n") + "\n}\n"
        case .json:
            var tokens: [String: Any] = [:]
            for (i, color) in entries {
                let components = [color.red, color.green, color.blue].map { Double($0) / 255 }
                let value: [String: Any] = ["colorSpace": "srgb", "components": components, "hex": color.hex]
                tokens[name(i)] = ["$type": "color", "$value": value] as [String: Any]
            }
            let data = try JSONSerialization.data(
                withJSONObject: tokens, options: [.prettyPrinted, .sortedKeys])
            return String(decoding: data, as: UTF8.self) + "\n"
        case .catalog:
            return filename + "\n"
                + entries.map { "    \(name($0.offset)).colorset    \($0.element.hex)" }.joined(
                    separator: "\n")
        }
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
        for (i, color) in palette.colors.enumerated() {
            let folder = temporary.appending(path: name(i) + ".colorset", directoryHint: .isDirectory)
            try manager.createDirectory(at: folder, withIntermediateDirectories: false)
            let components = [
                "red": String(Double(color.red) / 255), "green": String(Double(color.green) / 255),
                "blue": String(Double(color.blue) / 255), "alpha": "1.000",
            ]
            let space: [String: Any] = ["color-space": "srgb", "components": components]
            let item: [String: Any] = ["idiom": "universal", "color": space]
            try write(["colors": [item], "info": info], to: folder)
        }
        // A move fails if a catalog with the same name already exists.
        try manager.moveItem(at: temporary, to: destination)
    }
}
