import ChromaCore
import Foundation

struct ProjectOptions: Codable, Equatable {
    var module = "ChromaTheme"
    var packageID: UUID?
    var swiftFileID: UUID?
    var harmony: Harmony?
    var useSelectedBase = false
    var direction: CreativeDirection?
}

/// The palette remains on SavedPalette for library thumbnails and legacy compatibility.
struct ProjectSnapshot: Equatable, Codable {
    struct Value: Equatable, Codable {
        let token: Token
        let mode: Appearance
        let resolved: String
        let pinned: Bool
    }

    let generator: Int
    let options: ProjectOptions
    let selection: Int
    let locks: [Int]
    let values: [Value]

    init(system: DesignSystem, options: ProjectOptions, selection: Int, locked: Set<Int>) {
        generator = 1
        self.options = options
        self.selection = selection
        locks = locked.sorted()
        values = Token.allCases.flatMap { token in
            Appearance.allCases.map { mode in
                let resolved: String
                switch system[token, mode] {
                case .system: resolved = "system"
                case .color(let color): resolved = color.hex
                }
                return Value(
                    token: token, mode: mode, resolved: resolved, pinned: system.isOverridden(token, mode))
            }
        }
    }

    func restore(palette: Palette) -> DesignSystem? {
        var system = DesignSystem(palette: palette)
        guard generator == 1, palette.colors.indices.contains(selection),
            locks.allSatisfy(palette.colors.indices.contains), Set(locks).count == locks.count,
            DesignPackage(system: system, name: options.module).isValid,
            values.count == Token.allCases.count * Appearance.allCases.count
        else { return nil }
        var decoded: [Token: [Appearance: TokenValue]] = [:]
        for value in values {
            guard decoded[value.token]?[value.mode] == nil else { return nil }
            let color: TokenValue
            if value.resolved == "system", system.supportsSystem(value.token) {
                color = .system
            } else if let rgb = RGB(hex: value.resolved) {
                color = .color(rgb)
            } else {
                return nil
            }
            decoded[value.token, default: [:]][value.mode] = color
            if value.pinned { system.set(color, for: value.token, in: value.mode) }
        }
        // Restore explicit decisions first. Freeze an old automatic color only if the
        // current generator can no longer reproduce its saved value.
        for token in Token.allCases {
            for mode in Appearance.allCases {
                guard let saved = decoded[token]?[mode] else { return nil }
                if system[token, mode] != saved { system.set(saved, for: token, in: mode) }
            }
        }
        return system
    }
}
