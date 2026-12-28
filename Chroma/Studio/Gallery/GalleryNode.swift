import ChromaCore

extension GallerySection {
    static let contexts = GallerySection(
        "In context",
        [
            .init("Account settings", accountScene),
            .init("Delete confirmation", confirmationScene),
            .init("Sync status", syncScene),
        ])

    private static let accountScene = GalleryNode.stack(
        [
            .stack(
                [
                    .row([
                        .label("Workspace / Preferences", .textTertiary, font: .caption),
                        .label("Account", .actionTint, font: .emphasis),
                    ])
                ], fill: .backgroundSecondary, padding: 12),
            .stack(
                [
                    .label("Account settings", font: .title),
                    .label("Manage your profile and sign-in preferences.", .textSecondary),
                    .stack(
                        [
                            .label("Profile", font: .heading),
                            .label("Display name", font: .emphasis),
                            .stack(
                                [
                                    .row(
                                        [
                                            .label("Alex Morgan", .selectionForeground)
                                        ], fill: .selectionBackground, padding: 3)
                                ], fill: .surfacePrimary, border: .borderFocus, padding: 9),
                            .label("Recovery email", font: .emphasis),
                            .stack(
                                [
                                    .label("name@example.com", .textPlaceholder)
                                ], fill: .fillTertiary, border: .borderStandard, padding: 10),
                            .label(
                                "exclamationmark.circle", "Enter a recovery email to continue.", .statusError,
                                font: .caption),
                        ], fill: .backgroundGroupedSecondary, padding: 16),
                    .stack(
                        [
                            .label("Sign-in preferences", font: .heading),
                            .stack(
                                [
                                    .row(
                                        [
                                            .label("switch.2", "Sign in with a passkey", .textDisabled)
                                        ], fill: .fillQuaternary, padding: 9),
                                    .label(
                                        "Available once your recovery email is verified.", .textQuaternary,
                                        font: .caption),
                                ], fill: .backgroundGroupedTertiary, padding: 12),
                        ], fill: .backgroundGroupedSecondary, padding: 16),
                    .row(
                        [
                            .row(
                                [.label("Save changes", .textDisabled, font: .emphasis)],
                                fill: .actionDisabled, padding: 9),
                            .row(
                                [
                                    .label("View security activity", .actionOnPrimary, font: .emphasis)
                                ], fill: .actionPrimary, padding: 9),
                        ], spacing: 12),
                ], fill: .backgroundGrouped, padding: 20),
        ], fill: .backgroundPrimary, padding: 8, spacing: 0)

    private static let confirmationScene = GalleryNode.stack(
        [
            .stack(
                [
                    .label("Saved routes", font: .title),
                    .label("Personal workspace", .textSecondary),
                ], fill: .surfaceSecondary, padding: 16),
            .stack(
                [
                    .stack(
                        [
                            .label("trash", "Delete saved route?", .textPrimary, font: .heading),
                            .label(
                                "The route will be removed from this workspace and synced devices.",
                                .textSecondary),
                            .stack(
                                [
                                    .label("Mirror Lake Loop", font: .emphasis),
                                    .label("8.2 km · 4 waypoints", .textTertiary, font: .caption),
                                ], fill: .surfaceContainer, border: .borderStrong, padding: 12),
                            .row(
                                [
                                    .label(
                                        "info.circle", "Other saved routes are unaffected.", .textInverse,
                                        font: .caption)
                                ], fill: .textPrimary, padding: 7),
                            .divider(.separatorOpaque),
                            .row([
                                .row(
                                    [.label("Cancel", .actionOnSecondary, font: .emphasis)],
                                    fill: .actionSecondary, padding: 9),
                                .row(
                                    [.label("Delete route", .actionDestructive, font: .emphasis)], padding: 9),
                            ]),
                        ], fill: .surfaceElevated, padding: 20)
                ], padding: 22),
        ], fill: .backgroundPrimary, spacing: 0)

    private static let syncScene = GalleryNode.stack(
        [
            .label("Sync status", font: .title),
            .row([
                .label("mountain.2.fill", "Trailworks", .brandPrimary, font: .heading),
                .label("laptopcomputer", "Desk", .brandSecondary, font: .caption),
                .label("iphone", "Phone", .brandTertiary, font: .caption),
            ]),
            .stack(
                [
                    .row([
                        .label("star.fill", "Priority", .brandAccent, font: .caption),
                        .label("folder", "Shared", .brandComplementary, font: .caption),
                    ]),
                    .divider(.separatorStandard),
                    .label("checkmark.circle.fill", "Routes synced", .statusSuccess),
                    .divider(.separatorStandard),
                    .label("exclamationmark.triangle.fill", "Photos waiting for Wi-Fi", .statusWarning),
                    .divider(.separatorStandard),
                    .label("xmark.circle.fill", "Track export failed", .statusError),
                    .divider(.separatorStandard),
                    .label("info.circle.fill", "Next sync at 4:30 PM", .statusInformation),
                ], fill: .surfaceCard, border: .borderSubtle, padding: 16),
            .stack(
                [
                    .label("Checking connected devices…", .textSecondary, font: .caption),
                    .row([
                        .bar(.fillPrimary, width: 90),
                        .bar(.fillSecondary, width: 66),
                    ]),
                ], fill: .backgroundTertiary, padding: 14),
        ], fill: .backgroundPrimary, padding: 20)
}

/// Scene elements carry the roles that actually paint them. The same tree drives rendering and navigation.
struct GalleryNode {
    enum Content {
        case native(GalleryControl)
        case reference(GalleryReference)
        case stack([GalleryNode], horizontal: Bool, spacing: Double)
        case label(String, symbol: String?, Token, FontStyle)
        case divider(Token)
        case bar(Token, width: Double)
    }

    enum FontStyle {
        case body, caption, emphasis, heading, title, largeTitle, title1, headline, subheadline, callout,
            footnote, caption2
        case bold, italic, underline, strike, code
        case ultraLight, thin, light, medium, semibold, heavy, black
        case rounded, serif, compressed, condensed, expanded, digits
        case dotted, dashed, dashDot, dashDotDot, strikeDot, strikeDash, strikeDashDot, strikeDashDotDot
    }

    let content: Content
    var fill: Token? = nil
    var border: Token? = nil
    var padding: Double = 0
    var radius: Double = 8
    enum GlassStyle {
        case regular, clear, prominent, prominentClear
        var tinted: Bool { self == .prominent || self == .prominentClear }
    }
    var glass: GlassStyle?

    func rounded(_ radius: Double) -> Self {
        var copy = self
        copy.radius = radius
        return copy
    }

    static func stack(
        _ items: [Self], fill: Token? = nil, border: Token? = nil, padding: Double = 0, spacing: Double = 11
    ) -> Self {
        Self(
            content: .stack(items, horizontal: false, spacing: spacing), fill: fill, border: border,
            padding: padding)
    }

    static func row(
        _ items: [Self], fill: Token? = nil, border: Token? = nil, padding: Double = 0, spacing: Double = 10
    ) -> Self {
        Self(
            content: .stack(items, horizontal: true, spacing: spacing), fill: fill, border: border,
            padding: padding)
    }

    static func label(_ text: String, _ token: Token = .textPrimary, font: FontStyle = .body) -> Self {
        Self(content: .label(text, symbol: nil, token, font))
    }

    static func label(_ symbol: String, _ text: String, _ token: Token, font: FontStyle = .body) -> Self {
        Self(content: .label(text, symbol: symbol, token, font))
    }

    static func divider(_ token: Token) -> Self { Self(content: .divider(token)) }

    static func bar(_ token: Token, width: Double) -> Self { Self(content: .bar(token, width: width)) }

    private var ownRoles: Set<Token> {
        var roles = Set([fill, border].compactMap { $0 })
        if glass?.tinted == true { roles.insert(.actionPrimary) }
        switch content {
        case .native, .reference: break
        case .stack: break
        case .label(_, _, let token, _), .divider(let token), .bar(let token, _): roles.insert(token)
        }
        return roles
    }

    var roles: Set<Token> {
        guard case .stack(let children, _, _) = content else { return ownRoles }
        return children.reduce(into: ownRoles) { $0.formUnion($1.roles) }
    }

}
