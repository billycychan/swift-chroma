import ChromaCore
import Foundation

struct SavedPalette: Identifiable, Equatable, Codable {
    let id: UUID
    var name: String
    var collection: String
    var favorite: Bool
    private let colors: [String]
    private let appearances: Appearances?

    // Persist the resolved colors by role so changes to the generator never alter a snapshot.
    private struct Appearances: Equatable, Codable {
        let light: [String: String]
        let dark: [String: String]

        init(_ theme: InterfaceTheme) {
            light = Dictionary(
                uniqueKeysWithValues: ThemeRole.allCases.map { ($0.rawValue, theme[$0, dark: false].hex) })
            dark = Dictionary(
                uniqueKeysWithValues: ThemeRole.allCases.map { ($0.rawValue, theme[$0, dark: true].hex) })
        }
    }

    init(name: String, palette: Palette, theme: InterfaceTheme? = nil) {
        id = UUID()
        self.name = name
        collection = ""
        favorite = false
        colors = palette.colors.map(\.hex)
        appearances = theme.map(Appearances.init)
    }

    var palette: Palette? {
        guard colors.count == 5 else { return nil }
        return Palette(colors: colors.compactMap(RGB.init(hex:)))
    }

    var theme: InterfaceTheme? {
        guard let appearances, let palette,
            appearances.light.count == ThemeRole.allCases.count,
            appearances.dark.count == ThemeRole.allCases.count
        else { return nil }
        var theme = InterfaceTheme(palette: palette)
        for role in ThemeRole.allCases {
            guard let light = appearances.light[role.rawValue].flatMap(RGB.init(hex:)),
                let dark = appearances.dark[role.rawValue].flatMap(RGB.init(hex:))
            else { return nil }
            theme[role, dark: false] = light
            theme[role, dark: true] = dark
        }
        return theme
    }

    var hasTheme: Bool { appearances != nil }
    var isValid: Bool { palette != nil && (!hasTheme || theme != nil) }

    func matches(_ query: String) -> Bool {
        if query.isEmpty || name.localizedStandardContains(query)
            || collection.localizedStandardContains(query)
            || colors.contains(where: { $0.localizedStandardContains(query) })
        {
            return true
        }
        guard let appearances else { return false }
        return appearances.light.values.contains { $0.localizedStandardContains(query) }
            || appearances.dark.values.contains { $0.localizedStandardContains(query) }
    }
}
