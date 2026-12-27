import ChromaCore

struct CatalogAsset: Identifiable, Sendable {
    /// Directory-relative path. Keep groups so two assets with the same leaf can be reviewed separately.
    let id: String
    let variants: [Appearance: TokenValue]
    let issue: String?

    enum Match: String {
        case token = "Token name"
        case snippet = "Chroma snippet name"
        case alias = "Possible alias"
        case manual = "Manual selection"
    }

    var suggestion: Token? { match?.token }

    func basis(for choice: Token?) -> Match? {
        guard issue == nil, let choice else { return nil }
        guard let match, match.token == choice else { return .manual }
        return match.basis
    }

    private var match: (token: Token, basis: Match)? {
        guard issue == nil else { return nil }
        let components = id.split(separator: "/")
        guard let last = components.last else { return nil }
        let leaf = Self.key(String(last))
        let grouped = Self.key(components.suffix(2).joined())
        if let token = Self.names[leaf] ?? Self.names[grouped] { return (token, .token) }
        if let token = Self.snippetNames[leaf] { return (token, .snippet) }
        if let token = Self.aliases[leaf] { return (token, .alias) }
        return nil
    }

    private static func key(_ text: String) -> String {
        text.lowercased().filter { $0.isLetter || $0.isNumber }
    }

    private static let names = Dictionary(uniqueKeysWithValues: Token.allCases.map { (key($0.rawValue), $0) })

    private static let snippetNames = Dictionary(
        uniqueKeysWithValues: ThemeRole.allCases.map { (key("Chroma" + $0.rawValue), $0.token) })

    private static let aliases: [String: Token] = [
        "accentcolor": .actionTint, "tint": .actionTint, "label": .textPrimary,
        "primarytext": .textPrimary, "secondarytext": .textSecondary,
        "background": .backgroundPrimary, "surface": .surfacePrimary,
        "success": .statusSuccess, "warning": .statusWarning, "error": .statusError,
        "information": .statusInformation, "destructive": .actionDestructive,
    ]
}
