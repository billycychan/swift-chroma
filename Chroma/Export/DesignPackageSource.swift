import ChromaCore
import Foundation

extension DesignPackage {
    var swiftUISource: String {
        let body = namespace(named: "Theme", type: "Color") { token in
            if systemReferences(token).isEmpty {
                return "Color(\"\(assetName(token))\", bundle: .module)"
            }
            return "Color(NativeTheme.\(token.rawValue))"
        }
        return "import SwiftUI\n\n" + body + scaleSource
    }

    func platformSource(isMac: Bool) throws -> String {
        let framework = isMac ? "AppKit" : "UIKit"
        let type = isMac ? "NSColor" : "UIColor"
        var usesMixedColors = false
        let body = try namespace(named: "NativeTheme", type: type) { token in
            let references = systemReferences(token)
            let asset = "asset(\"\(assetName(token))\")"
            if references.isEmpty { return asset }
            guard let mapping = token.platformNames else {
                throw CocoaError(.fileWriteInvalidFileName)
            }
            let base = isMac ? mapping.appKit.rawValue : mapping.uiKit
            if references.count == Appearance.allCases.count { return ".\(base)" }
            usesMixedColors = true
            let modes = references.map { "." + $0.rawValue }.joined(separator: ", ")
            return "adaptive(\(asset), system: .\(base), in: [\(modes)])"
        }

        let initializer =
            isMac
            ? "NSColor(named: NSColor.Name(name), bundle: .module)"
            : "UIColor(named: name, in: .module, compatibleWith: nil)"
        var source = """
            #if canImport(\(framework))
            import \(framework)

            \(body)
            private func asset(_ name: String) -> \(type) {
                guard let color = \(initializer) else {
                    preconditionFailure("Missing color asset \\(name) in \(name)")
                }
                return color
            }

            """
        if usesMixedColors {
            source += "\nprivate enum Variant { case light, dark, lightHigh, darkHigh }\n\n"
            source += isMac ? appKitProvider : uiKitProvider
        }
        return source + "#endif\n"
    }

    private func namespace(named name: String, type: String, value: (Token) throws -> String) rethrows
        -> String
    {
        let groups = Dictionary(grouping: Token.allCases, by: \.group)
        var source = "public enum \(name) {\n"
        for group in groups.keys.sorted() {
            let groupType = group.capitalized + "Colors"
            source += "    public static let \(group) = \(groupType)()\n"
            source += "    public struct \(groupType): Sendable {\n"
            for token in groups[group] ?? [] {
                source += "        public var \(token.name): \(type) { \(try value(token)) }\n"
            }
            source += "    }\n\n"
        }
        return String(source.dropLast()) + "}\n"
    }

    private var uiKitProvider: String {
        """
        private func adaptive(_ custom: UIColor, system: UIColor, in modes: Set<Variant>) -> UIColor {
            UIColor { traits in
                let dark = traits.userInterfaceStyle == .dark
                let mode: Variant = traits.accessibilityContrast == .high
                    ? (dark ? .darkHigh : .lightHigh)
                    : (dark ? .dark : .light)
                return (modes.contains(mode) ? system : custom).resolvedColor(with: traits)
            }
        }

        """
    }

    private var appKitProvider: String {
        """
        private func adaptive(_ custom: NSColor, system: NSColor, in modes: Set<Variant>) -> NSColor {
            NSColor(name: nil) { appearance in
                let mode: Variant
                switch appearance.bestMatch(from: [
                    .accessibilityHighContrastDarkAqua, .accessibilityHighContrastAqua, .darkAqua, .aqua
                ]) {
                case .accessibilityHighContrastDarkAqua: mode = .darkHigh
                case .accessibilityHighContrastAqua: mode = .lightHigh
                case .darkAqua: mode = .dark
                default: mode = .light
                }
                return modes.contains(mode) ? system : custom
            }
        }

        """
    }
}
