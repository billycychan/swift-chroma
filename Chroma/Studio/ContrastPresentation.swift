import ChromaCore

extension ContrastCoverage {
    var summary: String {
        "\(belowTarget) below target · " + sources
    }

    var breakdown: String {
        "\(total) checks · " + sources
    }

    private var sources: String {
        var parts: [String] = []
        if measured > 0 { parts.append("\(measured) exact") }
        if platform > 0 { parts.append("\(platform) Mac \(platform == 1 ? "estimate" : "estimates")") }
        if preview > 0 { parts.append("\(preview) preview \(preview == 1 ? "estimate" : "estimates")") }
        if unavailable > 0 { parts.append("\(unavailable) unavailable") }
        return parts.joined(separator: " · ")
    }
}

extension ContrastCheck {
    var component: String {
        switch (foreground, background) {
        case (_, .fillTertiary): "Trail search field"
        case (.actionTint, .surfaceElevated): "Mac toolbar controls"
        case (.actionTint, .surfaceCard): "Elevation chart"
        case (.actionTint, .backgroundPrimary): "Trail navigation"
        case (.actionTint, _): "Settings controls"
        case (.borderFocus, _): "Focus ring"
        case (.borderStrong, _): "Card outline"
        case (.textPrimary, .surfaceCard): "Metric title"
        case (.textSecondary, .surfaceCard): "Metric subtitle"
        default: foreground.componentUsage ?? foreground.title
        }
    }

    func involves(_ token: Token, in mode: Appearance) -> Bool {
        appearance == mode && (foreground == token || background == token || backing == token)
    }
}
