import ChromaCore

struct CatalogAsset: Identifiable, Sendable {
    /// Directory-relative path. Keep groups so two assets with the same leaf can be reviewed separately.
    let id: String
    let variants: [Appearance: TokenValue]
    let issue: String?

    var suggestion: Token? {
        guard issue == nil else { return nil }
        let components = id.split(separator: "/")
        guard let last = components.last else { return nil }
        let leaf = Self.key(String(last))
        let grouped = Self.key(components.suffix(2).joined())
        return Self.names[leaf] ?? Self.names[grouped] ?? Self.aliases[leaf]
    }

    private static func key(_ text: String) -> String {
        text.lowercased().filter { $0.isLetter || $0.isNumber }
    }

    private static let names = Dictionary(uniqueKeysWithValues: Token.allCases.map { (key($0.rawValue), $0) })

    private static let aliases: [String: Token] = [
        "accentcolor": .actionTint, "tint": .actionTint, "label": .textPrimary,
        "primarytext": .textPrimary, "secondarytext": .textSecondary,
        "background": .backgroundPrimary, "surface": .surfacePrimary,
        "success": .statusSuccess, "warning": .statusWarning, "error": .statusError,
        "information": .statusInformation, "destructive": .actionDestructive,
        "chromabackground": .backgroundPrimary, "chromasurface": .surfacePrimary,
        "chromaprimarytext": .textPrimary, "chromaaccent": .actionPrimary, "chromaonaccent": .actionOnPrimary,
    ]
}
