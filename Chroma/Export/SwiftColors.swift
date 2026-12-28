import ChromaCore
import Foundation

enum SwiftColor: Hashable, Codable, Sendable {
    case role(Token)
    case swatch(BrandFamily)

    static let swatches = BrandFamily.allCases.filter { $0 != .neutral }.map(Self.swatch)
    static let roles = Token.allCases.map(Self.role)

    var name: String {
        switch self {
        case .role(let token): token.group + token.name.prefix(1).uppercased() + token.name.dropFirst()
        case .swatch(let family): "source" + family.rawValue.capitalized
        }
    }

    var title: String {
        switch self {
        case .role(let token): token.rawValue
        case .swatch(let family): family.rawValue.capitalized
        }
    }

    var companion: SwiftColor? {
        switch self {
        case .role(.actionPrimary): .role(.actionOnPrimary)
        case .role(.actionSecondary): .role(.actionOnSecondary)
        case .role(.selectionBackground): .role(.selectionForeground)
        default: nil
        }
    }

    func value(in system: DesignSystem, mode: Appearance) -> TokenValue {
        switch self {
        case .role(let token): system[token, mode]
        case .swatch(let family): .color(system.foundations[family])
        }
    }
}

struct SwiftSelection: Equatable, Codable, Sendable {
    var prefix = "App"
    var colors: Set<SwiftColor> = []

    init(_ colors: Set<SwiftColor>) {
        self.colors = colors
    }

    init(focusing color: SwiftColor) {
        select(color)
    }

    mutating func select(_ color: SwiftColor) {
        colors.insert(color)
        if let companion = color.companion { colors.insert(companion) }
    }

    func including(_ color: SwiftColor) -> Self {
        guard !colors.contains(color) else { return self }
        var result = self
        result.select(color)
        return result
    }

    var ordered: [SwiftColor] {
        (SwiftColor.roles + SwiftColor.swatches).filter(colors.contains)
    }

    var issue: String? {
        guard prefix.wholeMatch(of: /[A-Z][A-Za-z0-9]{0,31}/) != nil else {
            return "Start with a capital letter. Use up to 32 English letters or digits."
        }
        guard !colors.isEmpty, ordered.count == colors.count else { return "Select at least one color." }
        return nil
    }

    var hasPrimary: Bool {
        colors.isSuperset(of: [.role(.actionPrimary), .role(.actionOnPrimary)])
    }

    var example: String {
        let name = ordered.first.map(accessor) ?? ""
        return
            hasPrimary
            ? """
            Button {} label: {
                Label("Start hike", systemImage: "figure.hiking")
                    .font(.headline)
                    .foregroundStyle(\(accessor(.role(.actionOnPrimary))))
                    .padding(.horizontal, 22).padding(.vertical, 10)
                    .background(\(accessor(.role(.actionPrimary))), in: .capsule)
            }
            .buttonStyle(.plain)
            """ : "Text(\"Hello\").foregroundStyle(\(name))"
    }

    func accessor(_ color: SwiftColor) -> String {
        "." + prefix.prefix(1).lowercased() + prefix.dropFirst() + color.name.prefix(1).uppercased()
            + color.name.dropFirst()
    }
}

struct SwiftColors {
    let system: DesignSystem
    let selection: SwiftSelection

    func source() throws -> String {
        guard selection.issue == nil else { throw CocoaError(.fileWriteInvalidFileName) }
        let namespace = selection.prefix + "Colors"
        let colors = selection.ordered
        let styles = colors.map {
            "    static var \(selection.accessor($0).dropFirst()): Color { Color(\(namespace).\($0.name)) }"
        }
        var members: [String] = []
        var adaptive = false
        var usesRGB = false
        for color in colors {
            let values = Appearance.allCases.map { color.value(in: system, mode: $0) }
            let native = values.contains(.system)
            if native {
                guard case .role(let role) = color, let names = role.platformNames else {
                    throw CocoaError(.fileWriteUnknown)
                }
                members.append(
                    """
                        private static var \(color.name)System: NativeColor {
                            #if canImport(UIKit)
                            .\(names.uiKit)
                            #else
                            .\(names.appKit.rawValue)
                            #endif
                        }
                    """)
            }
            let expressions = values.map { value -> String in
                guard case .color(let rgb) = value else { return color.name + "System" }
                usesRGB = true
                return "rgb(0x\(rgb.hex.dropFirst()))"
            }
            if expressions.allSatisfy({ $0 == expressions[0] }) {
                members.append("    static var \(color.name): NativeColor { \(expressions[0]) }")
            } else {
                adaptive = true
                let arguments = zip(Appearance.allCases, expressions).map {
                    "            \($0.rawValue): \($1)"
                }
                members.append(
                    """
                        static var \(color.name): NativeColor {
                            adaptive(
                    \(arguments.joined(separator: ",\n"))
                            )
                        }
                    """)
            }
        }
        if usesRGB { members.append(Self.rgb) }
        if adaptive { members.append(Self.provider) }
        return """
            // Generated by Chroma. Keep custom extensions in a separate file.
            import SwiftUI
            #if canImport(UIKit)
            import UIKit
            #else
            import AppKit
            #endif

            extension ShapeStyle where Self == Color {
            \(styles.joined(separator: "\n"))
            }

            enum \(namespace) {
                #if canImport(UIKit)
                typealias NativeColor = UIColor
                #else
                typealias NativeColor = NSColor
                #endif

            \(members.joined(separator: "\n\n"))
            }

            """
    }

    private static let rgb = """
            private static func rgb(_ hex: UInt32) -> NativeColor {
                let red = CGFloat((hex >> 16) & 255) / 255
                let green = CGFloat((hex >> 8) & 255) / 255
                let blue = CGFloat(hex & 255) / 255
                #if canImport(UIKit)
                return UIColor(red: red, green: green, blue: blue, alpha: 1)
                #else
                return NSColor(srgbRed: red, green: green, blue: blue, alpha: 1)
                #endif
            }
        """

    private static let provider = """
            private static func adaptive(
                light: NativeColor, dark: NativeColor, lightHigh: NativeColor, darkHigh: NativeColor
            ) -> NativeColor {
                #if canImport(UIKit)
                UIColor { traits in
                    let high = traits.accessibilityContrast == .high
                    let color = traits.userInterfaceStyle == .dark
                        ? (high ? darkHigh : dark)
                        : (high ? lightHigh : light)
                    return color.resolvedColor(with: traits)
                }
                #else
                NSColor(name: nil) { appearance in
                    switch appearance.bestMatch(from: [
                        .accessibilityHighContrastDarkAqua, .accessibilityHighContrastAqua, .darkAqua, .aqua
                    ]) {
                    case .accessibilityHighContrastDarkAqua: darkHigh
                    case .accessibilityHighContrastAqua: lightHigh
                    case .darkAqua: dark
                    default: light
                    }
                }
                #endif
            }
        """
}
