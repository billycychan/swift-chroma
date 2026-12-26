import ChromaCore
import Foundation

extension PaletteExport {
    /// The companion for a catalog references assets. The standalone source embeds both appearances.
    func swiftSource() throws -> String {
        guard isValid else { throw CocoaError(.fileWriteInvalidFileName) }
        func literal(_ color: RGB) -> String {
            "Color(.sRGB, red: \(color.red) / 255.0, green: \(color.green) / 255.0, blue: \(color.blue) / 255.0)"
        }

        let properties = entries.map { entry in
            let declaration = "    static let \(entry.key) = "
            if format == .catalog { return declaration + "Color(\"\(entry.name)\")" }
            guard let dark = entry.dark else { return declaration + literal(entry.light) }
            return """
                \(declaration)Color(Pair(
                        light: \(literal(entry.light)),
                        dark: \(literal(dark))
                    ))
                """
        }
        var source = "import SwiftUI\n\n"
        if isTheme && format != .catalog {
            source += "@available(iOS 17, macOS 14, tvOS 17, watchOS 10, *)\n"
        }
        source += "enum \(namespace) {\n" + properties.joined(separator: "\n") + "\n"
        if isTheme && format != .catalog {
            source += """

                    private struct Pair: ShapeStyle, Hashable {
                        let light: Color
                        let dark: Color

                        func resolve(in environment: EnvironmentValues) -> Color.Resolved {
                            let color = environment.colorScheme == .dark ? dark : light
                            return color.resolve(in: environment)
                        }
                    }

                """
        }
        return source + "}\n"
    }
}
