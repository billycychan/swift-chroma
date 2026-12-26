/// The two independent axes of an adaptive color set.
public enum Appearance: String, CaseIterable, Codable, Sendable {
    case light, dark, lightHigh, darkHigh

    public var isDark: Bool { self == .dark || self == .darkHigh }
    public var isHigh: Bool { self == .lightHigh || self == .darkHigh }
}

/// A dynamic, platform-supplied reference or an exact opaque sRGB color.
/// A system reference deliberately has no RGB bytes to export or measure.
public enum TokenValue: Equatable, Sendable {
    case system
    case color(RGB)
}

/// Raw values form both the stable document keys and the Swift API paths.
public enum Token: String, CaseIterable, Codable, Sendable {
    case brandPrimary = "brand.primary"
    case brandSecondary = "brand.secondary"
    case brandTertiary = "brand.tertiary"
    case brandAccent = "brand.accent"
    case brandComplementary = "brand.complementary"

    case textPrimary = "text.primary"
    case textSecondary = "text.secondary"
    case textTertiary = "text.tertiary"
    case textQuaternary = "text.quaternary"
    case textPlaceholder = "text.placeholder"
    case textDisabled = "text.disabled"
    case textInverse = "text.inverse"

    case backgroundPrimary = "background.primary"
    case backgroundSecondary = "background.secondary"
    case backgroundTertiary = "background.tertiary"
    case backgroundGrouped = "background.grouped"
    case backgroundGroupedSecondary = "background.groupedSecondary"
    case backgroundGroupedTertiary = "background.groupedTertiary"

    case surfacePrimary = "surface.primary"
    case surfaceSecondary = "surface.secondary"
    case surfaceElevated = "surface.elevated"
    case surfaceCard = "surface.card"
    case surfaceContainer = "surface.container"

    case actionPrimary = "action.primary"
    case actionSecondary = "action.secondary"
    case actionOnPrimary = "action.onPrimary"
    case actionOnSecondary = "action.onSecondary"
    case actionTint = "action.tint"
    case actionDestructive = "action.destructive"
    case actionDisabled = "action.disabled"

    case statusSuccess = "status.success"
    case statusWarning = "status.warning"
    case statusError = "status.error"
    case statusInformation = "status.information"

    case borderSubtle = "border.subtle"
    case borderStandard = "border.standard"
    case borderStrong = "border.strong"
    case borderFocus = "border.focus"

    case fillPrimary = "fill.primary"
    case fillSecondary = "fill.secondary"
    case fillTertiary = "fill.tertiary"
    case fillQuaternary = "fill.quaternary"

    case separatorStandard = "separator.standard"
    case separatorOpaque = "separator.opaque"

    case selectionBackground = "selection.background"
    case selectionForeground = "selection.foreground"

    public var group: String { String(rawValue.prefix { $0 != "." }) }
    public var name: String { String(rawValue.drop { $0 != "." }.dropFirst()) }

    public var title: String {
        switch self {
        case .actionOnPrimary: "On primary"
        case .actionOnSecondary: "On secondary"
        case .backgroundGroupedSecondary: "Grouped secondary"
        case .backgroundGroupedTertiary: "Grouped tertiary"
        default: name.prefix(1).uppercased() + name.dropFirst()
        }
    }
}
