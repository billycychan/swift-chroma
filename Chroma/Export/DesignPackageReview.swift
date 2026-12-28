import ChromaCore
import Foundation

struct PackageReview: Sendable, Equatable {
    struct Change: Sendable, Equatable {
        let token: Token
        let appearance: Appearance
        let before: TokenValue
        let after: TokenValue
    }

    let folder: URL
    let proposed: String
    let revision: String
    let paths: [String]
    let previous: [Token: [Appearance: TokenValue]]?
    let changes: [Change]

    init(folder: URL, proposed: String, revision: String, paths: [String], usage: Data?, system: DesignSystem)
    {
        self.folder = folder
        self.proposed = proposed
        self.revision = revision
        self.paths = paths
        let baseline = usage.flatMap(Self.readUsage)
        previous = baseline
        changes = Token.allCases.flatMap { token in
            Appearance.allCases.compactMap { mode -> Change? in
                let after = system[token, mode]
                guard let before = baseline?[token]?[mode], before != after else { return nil }
                return Change(token: token, appearance: mode, before: before, after: after)
            }
        }
    }

    private static func readUsage(_ data: Data) -> [Token: [Appearance: TokenValue]]? {
        let rows = String(decoding: data, as: UTF8.self).split(separator: "\n")
        guard
            rows.contains(
                "| SwiftUI | Light | Dark | Light increased | Dark increased | System mapping (UIKit / AppKit) |"
            )
        else { return nil }
        var result: [Token: [Appearance: TokenValue]] = [:]
        for row in rows where row.hasPrefix("| `Theme.") {
            let cells = row.components(separatedBy: " | ")
            guard cells.count == 6, cells[0].hasSuffix("`"),
                let token = Token(rawValue: String(cells[0].dropFirst("| `Theme.".count).dropLast())),
                result[token] == nil
            else { return nil }
            for (mode, value) in zip(Appearance.allCases, cells.dropFirst()) {
                if value == "System" {
                    result[token, default: [:]][mode] = .system
                } else if let color = RGB(hex: value) {
                    result[token, default: [:]][mode] = .color(color)
                } else {
                    return nil
                }
            }
        }
        return result.count == Token.allCases.count ? result : nil
    }
}
