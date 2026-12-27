import ChromaCore

enum SummitExample: String, CaseIterable {
    case error = "Closed trail"
    case remove = "Remove bookmark on iPhone"
    case placeholder = "Empty display name"
    case preferences = "Enabled preferences"
    case selection = "Selected Mac sidebar item"

    var target: (screen: SummitScreen, token: Token) {
        switch self {
        case .error: (.detail, .statusError)
        case .remove: (.list, .actionDestructive)
        case .placeholder: (.settings, .textPlaceholder)
        case .preferences: (.settings, .actionTint)
        case .selection: (.list, .selectionBackground)
        }
    }
}

extension StudioModel {
    func showExample(_ state: SummitExample) {
        let target = state.target
        let origin = (example?.screen ?? screen, example?.desktop ?? desktop, target.token)
        if state == .selection { desktop = true }
        if state == .remove { desktop = false }
        screen = target.screen
        example = origin
        inspect(target.token, in: appearance)
    }

    /// Highlight the example in a copy. A second click can inspect another part of that same example.
    var previewSession: SummitSession {
        guard highlighting, !interacting else { return summit }
        if screen == .settings, example?.token == .actionTint {
            var sample = summit
            sample.alerts = true
            sample.offline = true
            return sample
        }
        let token = example?.token ?? inspectedToken
        guard screen.tokens(desktop: desktop).contains(token),
            !screen.visibleTokens(in: summit, desktop: desktop).contains(token)
        else { return summit }
        return summit.revealing(token, on: screen)
    }

    var visibleTokens: Set<Token> {
        screen.visibleTokens(in: previewSession, desktop: desktop)
    }

    var usageScreens: [SummitScreen] {
        let token = inspectedToken
        if token.macOnly { return [screen] }
        return SummitScreen.allCases.filter { $0.tokens(desktop: desktop).contains(token) }
    }

    func showUsage(on destination: SummitScreen) {
        interacting = false
        if screen == destination, visibleTokens.contains(inspectedToken) {
            highlighting = true
            return
        }
        let origin = (example?.screen ?? screen, example?.desktop ?? desktop, inspectedToken)
        if inspectedToken.macOnly { desktop = true }
        screen = destination
        highlighting = true
        example = origin
    }

    func stopHighlighting() {
        if let origin = example {
            screen = origin.screen
            desktop = origin.desktop
            example = nil
        }
        highlighting = false
    }

    func toggleHighlights() {
        if highlighting && visibleTokens.contains(inspectedToken) {
            stopHighlighting()
        } else if usageScreens.contains(screen) {
            showUsage(on: screen)
        } else if let first = usageScreens.first {
            showUsage(on: first)
        }
    }

    func outlines(_ token: Token, in mode: Appearance) -> Bool {
        guard !interacting, let selected = hoveredToken ?? (highlighting ? inspectedToken : nil) else {
            return false
        }
        if selected == token { return true }
        // Brand roles can drive live controls, but a pinned action breaks that link.
        return selected.group == "brand" && token.source == selected && !system.isOverridden(token, mode)
    }
}

extension Token {
    var macOnly: Bool { SummitScreen.desktopOnly.contains(self) }

    var source: Token? {
        switch self {
        case .actionPrimary, .actionTint: .brandPrimary
        case .actionSecondary: .brandSecondary
        case .actionOnPrimary: .actionPrimary
        case .actionOnSecondary: .actionSecondary
        default: nil
        }
    }

    var relatedColors: [Token] {
        switch self {
        case .brandPrimary: [.actionPrimary, .actionTint]
        case .brandSecondary: [.actionSecondary]
        case .actionPrimary: [.actionOnPrimary, .brandPrimary]
        case .actionSecondary: [.actionOnSecondary, .brandSecondary]
        case .actionOnPrimary: [.actionPrimary]
        case .actionOnSecondary: [.actionSecondary]
        case .actionTint: [.brandPrimary]
        case .actionDestructive: [.statusError]
        case .statusError: [.actionDestructive]
        case .surfaceCard: [.borderSubtle, .separatorStandard]
        case .borderSubtle, .separatorStandard: [.surfaceCard]
        case .textPrimary: [.textSecondary]
        case .textSecondary: [.textPrimary]
        case .selectionBackground: [.selectionForeground]
        case .selectionForeground: [.selectionBackground]
        default: []
        }
    }

    func usage(on screen: SummitScreen, desktop: Bool, session: SummitSession) -> String {
        if screen == .detail, let trail = Trail.routes.first(where: { $0.state == self }) {
            let route = session.route.state == self ? session.route : trail
            return "\(route.id) · \(route.status)"
        }
        switch (screen, self) {
        case (.detail, .actionPrimary), (.detail, .actionOnPrimary):
            let name =
                session.route.state == .statusError
                ? "Back to trails" : session.tracking ? "End hike" : "Start hike"
            return name + (self == .actionPrimary ? " · Fill" : " · Label")
        case (.detail, .actionSecondary), (.detail, .actionOnSecondary):
            let name = session.favorites.contains(session.route.id) ? "Saved" : "Save"
            return name + (self == .actionSecondary ? " · Fill" : " · Label")
        case (.detail, .actionTint): return "Navigation & elevation"
        case (.detail, .textPrimary): return "Title & values"
        case (.detail, .textSecondary): return "Location & metrics"
        case (.detail, .borderSubtle): return "Card outlines"
        case (.detail, .separatorStandard): return "Metric dividers"
        case (.list, .actionDestructive): return desktop ? "Remove bookmark" : "Swipe to remove bookmark"
        case (.list, .actionTint): return "Bookmarks & navigation"
        case (.list, .textPlaceholder): return "Find a trail"
        case (.list, .textPrimary): return "Trail names"
        case (.list, .textSecondary): return "Trail distances"
        case (.list, .statusError): return "Closed badge"
        case (.list, .statusSuccess): return "Open badges"
        case (.list, .statusWarning): return "Steep badge"
        case (.list, .statusInformation): return "Easy badge"
        case (.list, .fillTertiary): return "Search field"
        case (.settings, .textPlaceholder): return "Empty display name"
        case (.settings, .textPrimary): return "Preference labels"
        case (.settings, .textSecondary): return "Group headings"
        case (.settings, .statusSuccess): return "Offline maps icon"
        case (.settings, .statusInformation): return "Trail alerts icon"
        case (.settings, .actionTint): return "Preference controls"
        case (.settings, .actionDestructive): return "Clear bookmarks"
        case (.settings, .backgroundGroupedSecondary): return "Preference groups"
        case (_, .backgroundPrimary), (_, .backgroundGrouped): return "Page background"
        case (_, .separatorStandard): return "Row dividers"
        case (_, .selectionForeground): return "Selected sidebar label"
        case (_, .selectionBackground): return "Selected sidebar row"
        case (_, .surfaceSecondary): return "Sidebar background"
        case (_, .surfaceElevated): return "Title bar"
        default: return componentUsage ?? title
        }
    }
}
