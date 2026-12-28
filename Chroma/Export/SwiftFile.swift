import ChromaCore
import CryptoKit
import Foundation

struct SwiftFileRecord: Codable, Equatable, Sendable {
    let selection: SwiftSelection
    let digest: Data
    let values: [SwiftColor: [String]]

    init(output: SwiftColors, source: String) {
        selection = output.selection
        digest = Data(SHA256.hash(data: Data(source.utf8)))
        values = Dictionary(
            uniqueKeysWithValues: selection.ordered.map { item in
                let modes: [Appearance] = if case .swatch = item { [.light] } else { Appearance.allCases }
                return (
                    item,
                    modes.map { mode in
                        switch item.value(in: output.system, mode: mode) {
                        case .color(let rgb): return rgb.hex
                        case .system: return "System"
                        }
                    }
                )
            })
    }

    func value(_ role: Token, in mode: Appearance) -> TokenValue? {
        guard let index = Appearance.allCases.firstIndex(of: mode), let row = values[.role(role)],
            row.indices.contains(index)
        else { return nil }
        if row[index] == "System" { return .system }
        return RGB(hex: row[index]).map(TokenValue.color)
    }

    struct Change: Identifiable {
        let id: SwiftColor
        let details: [String]
    }

    func changes(from old: Self) -> [Change] {
        (SwiftColor.roles + SwiftColor.swatches).compactMap { color in
            let before = old.values[color]
            let after = values[color]
            var details: [String] = []
            if let before, let after {
                if old.selection.prefix != selection.prefix {
                    details.append("\(old.selection.accessor(color)) → \(selection.accessor(color))")
                }
                for (mode, pair) in zip(Appearance.allCases, zip(before, after)) where pair.0 != pair.1 {
                    let label = after.count == 1 ? "Fixed" : mode.title
                    details.append("\(label)  \(pair.0) → \(pair.1)")
                }
            } else if before != nil {
                details.append("Remove \(old.selection.accessor(color))")
            } else if after != nil {
                details.append("Add \(selection.accessor(color))")
            }
            return details.isEmpty ? nil : Change(id: color, details: details)
        }
    }

    enum Conflict: LocalizedError {
        case edited
        var errorDescription: String? {
            "The Swift file changed outside Chroma. Save a separate copy to keep your edits."
        }
    }

    @concurrent
    static func write(_ source: String, to url: URL, replacing old: Self?) async throws {
        let data = Data(source.utf8)
        guard let old else {
            try data.write(to: url, options: .withoutOverwriting)
            return
        }
        var coordinationError: NSError?
        var failure: Error?
        NSFileCoordinator().coordinate(writingItemAt: url, options: .forReplacing, error: &coordinationError)
        { target in
            do {
                let attributes = try FileManager.default.attributesOfItem(atPath: target.path)
                guard attributes[.type] as? FileAttributeType == .typeRegular,
                    try Data(SHA256.hash(data: Data(contentsOf: target))) == old.digest
                else { throw Conflict.edited }
                try data.write(to: target, options: .atomic)
            } catch { failure = error }
        }
        if let error = coordinationError ?? failure { throw error }
    }
}

struct SwiftFileLocation: Identifiable {
    let url: URL
    let record: SwiftFileRecord
    let bookmark: PackageBookmarks.Entry?
    var id: URL { url }
}
