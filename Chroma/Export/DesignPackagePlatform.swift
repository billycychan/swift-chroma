import AppKit
import ChromaCore

/// Match the semantic reference used in the Mac canvas to its exported Swift identifier.
enum AppKitReference: String {
    case alternateSelectedControlTextColor
    case controlBackgroundColor
    case disabledControlTextColor
    case gridColor
    case keyboardFocusIndicatorColor
    case labelColor
    case placeholderTextColor
    case quaternaryLabelColor
    case quaternarySystemFill
    case secondaryLabelColor
    case secondarySystemFill
    case selectedContentBackgroundColor
    case separatorColor
    case systemBlue
    case systemFill
    case systemGreen
    case systemOrange
    case systemRed
    case tertiaryLabelColor
    case tertiarySystemFill
    case textBackgroundColor
    case windowBackgroundColor

    var color: NSColor {
        switch self {
        case .alternateSelectedControlTextColor: .alternateSelectedControlTextColor
        case .controlBackgroundColor: .controlBackgroundColor
        case .disabledControlTextColor: .disabledControlTextColor
        case .gridColor: .gridColor
        case .keyboardFocusIndicatorColor: .keyboardFocusIndicatorColor
        case .labelColor: .labelColor
        case .placeholderTextColor: .placeholderTextColor
        case .quaternaryLabelColor: .quaternaryLabelColor
        case .quaternarySystemFill: .quaternarySystemFill
        case .secondaryLabelColor: .secondaryLabelColor
        case .secondarySystemFill: .secondarySystemFill
        case .selectedContentBackgroundColor: .selectedContentBackgroundColor
        case .separatorColor: .separatorColor
        case .systemBlue: .systemBlue
        case .systemFill: .systemFill
        case .systemGreen: .systemGreen
        case .systemOrange: .systemOrange
        case .systemRed: .systemRed
        case .tertiaryLabelColor: .tertiaryLabelColor
        case .tertiarySystemFill: .tertiarySystemFill
        case .textBackgroundColor: .textBackgroundColor
        case .windowBackgroundColor: .windowBackgroundColor
        }
    }
}

extension Token {
    var appKitColor: NSColor? { platformNames?.appKit.color }
    var appKitName: String? { platformNames?.appKit.rawValue }

    /// Native names are kept together so documentation and both bridges agree.
    var platformNames: (uiKit: String, appKit: AppKitReference)? {
        switch self {
        case .textPrimary: ("label", .labelColor)
        case .textSecondary: ("secondaryLabel", .secondaryLabelColor)
        case .textTertiary: ("tertiaryLabel", .tertiaryLabelColor)
        case .textQuaternary: ("quaternaryLabel", .quaternaryLabelColor)
        case .textPlaceholder: ("placeholderText", .placeholderTextColor)
        case .textDisabled, .actionDisabled: ("tertiaryLabel", .disabledControlTextColor)
        case .backgroundPrimary: ("systemBackground", .windowBackgroundColor)
        case .backgroundSecondary: ("secondarySystemBackground", .controlBackgroundColor)
        case .backgroundTertiary: ("tertiarySystemBackground", .textBackgroundColor)
        case .backgroundGrouped: ("systemGroupedBackground", .windowBackgroundColor)
        case .backgroundGroupedSecondary: ("secondarySystemGroupedBackground", .controlBackgroundColor)
        case .backgroundGroupedTertiary: ("tertiarySystemGroupedBackground", .textBackgroundColor)
        case .surfacePrimary: ("systemBackground", .controlBackgroundColor)
        case .surfaceSecondary: ("secondarySystemBackground", .windowBackgroundColor)
        case .surfaceElevated: ("tertiarySystemBackground", .textBackgroundColor)
        case .surfaceCard, .surfaceContainer: ("secondarySystemGroupedBackground", .controlBackgroundColor)
        case .actionDestructive, .statusError: ("systemRed", .systemRed)
        case .statusWarning: ("systemOrange", .systemOrange)
        case .statusSuccess: ("systemGreen", .systemGreen)
        case .statusInformation: ("systemBlue", .systemBlue)
        case .borderFocus: ("tintColor", .keyboardFocusIndicatorColor)
        case .fillPrimary: ("systemFill", .systemFill)
        case .fillSecondary: ("secondarySystemFill", .secondarySystemFill)
        case .fillTertiary: ("tertiarySystemFill", .tertiarySystemFill)
        case .fillQuaternary: ("quaternarySystemFill", .quaternarySystemFill)
        case .separatorStandard: ("separator", .separatorColor)
        case .separatorOpaque: ("opaqueSeparator", .gridColor)
        case .selectionBackground: ("tertiarySystemFill", .selectedContentBackgroundColor)
        case .selectionForeground: ("label", .alternateSelectedControlTextColor)
        default: nil
        }
    }
}
