import ChromaCore

/// A reversible draft. No studio state changes until the user accepts the mapping.
struct CatalogMapping {
    let assets: [CatalogAsset]
    let duplicates: [String: String]
    var choices: [String: Token] = [:]

    init(_ assets: [CatalogAsset]) {
        self.assets = assets
        var seen: [[String]: String] = [:]
        var duplicates: [String: String] = [:]
        for asset in assets where asset.issue == nil {
            choices[asset.id] = asset.suggestion
            let key = Appearance.allCases.map { slot in
                switch asset.variants[slot] {
                case .color(let value): value.hex
                case .system: "system"
                case nil: "missing"
                }
            }
            if let match = seen[key] {
                duplicates[asset.id] = match
            } else {
                seen[key] = asset.id
            }
        }
        self.duplicates = duplicates
    }

    /// A single token must have a single source. Never choose a winner by traversal order.
    var conflicts: Set<Token> {
        let groups = Dictionary(grouping: choices.values, by: { $0 })
        return Set(groups.compactMap { $1.count > 1 ? $0 : nil })
    }

    func applying(to base: DesignSystem) -> DesignSystem? {
        guard !choices.isEmpty, conflicts.isEmpty, Set(choices.keys).isSubset(of: Set(assets.map(\.id)))
        else { return nil }
        var draft = base
        for asset in assets {
            guard let role = choices[asset.id] else { continue }
            guard asset.issue == nil, !asset.variants.isEmpty else { return nil }
            for slot in Appearance.allCases {
                guard let value = asset.variants[slot] else { continue }
                guard value != .system || draft.supportsSystem(role) else { return nil }
                draft.set(value, for: role, in: slot)
            }
        }
        return draft
    }
}
