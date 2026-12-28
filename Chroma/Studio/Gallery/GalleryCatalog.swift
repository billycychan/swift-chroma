import ChromaCore

struct GallerySample {
    let title: String
    let node: GalleryNode

    init(_ title: String, _ node: GalleryNode) {
        self.title = title
        self.node = node
    }
}

struct GallerySection {
    let title: String
    let samples: [GallerySample]

    init(_ title: String, _ samples: [GallerySample]) {
        self.title = title
        self.samples = samples
    }

    static let catalog: [Self] = [
        buttons, buttonStates, native, references, configurations, buttonDetails,
        typography, typeDetails, fields, search, selection, controlStates, inputVariants,
        pickers, dates, menus, navigation, barItems, tabItems, layouts, lists, cells, accessories,
        cellStates, collections, surfaces, presentations, contentStates, feedback, progress,
        adjustments, indicators, symbols, foundations, contexts,
    ]
    static let roles = Set(catalog.flatMap { $0.samples.flatMap { $0.node.roles } })

    static let buttons = Self(
        "Buttons",
        [
            .init("Plain", .row([.label("Save")], padding: 7)),
            .init("Borderless", .row([.label("Save", .actionTint)], padding: 7)),
            .init("Gray · UIKit", .row([.label("Save")], fill: .fillSecondary, padding: 8)),
            .init("Tinted · UIKit", .row([.label("Save", .actionTint)], fill: .fillTertiary, padding: 8)),
            .init(
                "Bordered",
                .row([.label("Save")], fill: .surfaceSecondary, border: .borderStandard, padding: 8)),
            .init(
                "Bordered tinted · UIKit",
                .row([.label("Save", .actionTint)], fill: .fillQuaternary, border: .actionTint, padding: 8)),
            .init(
                "Bordered prominent",
                .row(
                    [.label("Save", .actionOnPrimary, font: .emphasis)], fill: .actionPrimary,
                    border: .borderStrong, padding: 8)),
            .init(
                "Filled · UIKit", .row([.label("Save", .actionOnPrimary)], fill: .actionPrimary, padding: 9)),
            .init(
                "Secondary", .row([.label("Cancel", .actionOnSecondary)], fill: .actionSecondary, padding: 8)),
            .init(
                "Destructive",
                .row([.label("trash", "Delete", .actionDestructive)], fill: .fillQuaternary, padding: 8)),
            .init("Link", .label("View details", .actionTint, font: .underline)),
            .init(
                "Icon only · Circle",
                .row([.icon("plus", .actionOnPrimary)], fill: .actionPrimary, padding: 10).rounded(30)),
            .init(
                "Icon and label · Capsule",
                .row([.label("square.and.arrow.up", "Share", .actionTint)], border: .actionTint, padding: 9)
                    .rounded(30)),
            .init(
                "Subtitle",
                .row(
                    [
                        .icon("icloud.and.arrow.down", .actionTint),
                        .stack(
                            [
                                .label("Download", font: .headline),
                                .label("12 MB", .textSecondary, font: .caption),
                            ], spacing: 1),
                    ], fill: .surfaceCard, border: .borderSubtle, padding: 9)),
            .init(
                "Edit and paste",
                .row([
                    .label("pencil", "Edit", .actionTint), .label("doc.on.clipboard", "Paste", .actionTint),
                ])),
            .init(
                "Help and rename",
                .row([
                    .icon("questionmark.circle", .actionTint), .label("pencil.line", "Rename", .actionTint),
                ])),
        ])

    static let buttonStates = Self(
        "Button states",
        ButtonState.allCases.map { state in
            let disabled = state == .disabled
            let ink: Token = disabled ? .textDisabled : .actionOnPrimary
            let fill: Token =
                disabled ? .actionDisabled : state == .pressed ? .actionSecondary : .actionPrimary
            let edge: Token? = state == .focused ? .borderFocus : state == .hovered ? .borderStrong : nil
            let label: GalleryNode =
                switch state {
                case .selected: .label("checkmark", "Saved", ink)
                case .loading: .label("progress.indicator", "Saving…", ink)
                case .pressed: .label("Save", .actionOnSecondary)
                default: .label("Save", ink)
                }
            return .init(
                state.rawValue, .row([.row([label], fill: fill, padding: 9)], border: edge, padding: 3))
        })

    enum ButtonState: String, CaseIterable {
        case normal = "Default"
        case hovered = "Hovered"
        case pressed = "Pressed"
        case focused = "Focused"
        case selected = "Selected"
        case disabled = "Disabled"
        case loading = "Loading"
    }

    static let typography = Self(
        "Typography",
        [
            .init("Large title", .label("Horizon", font: .largeTitle)),
            .init("Title", .label("Horizon", font: .title1)),
            .init("Title 2", .label("Horizon", font: .title)),
            .init("Title 3", .label("Horizon", font: .heading)),
            .init("Headline", .label("Weekend trips", font: .headline)),
            .init("Subheadline", .label("Weekend trips", font: .subheadline)),
            .init("Body", .label("Follow the ridge east.")),
            .init("Callout", .label("Follow the ridge east.", font: .callout)),
            .init("Footnote", .label("Updated yesterday", .textSecondary, font: .footnote)),
            .init("Caption", .label("Photo by Alex", .textTertiary, font: .caption)),
            .init("Caption 2", .label("Photo by Alex", .textQuaternary, font: .caption2)),
            .init("Bold", .label("Alpine lake", font: .bold)),
            .init("Italic", .label("Alpine lake", font: .italic)),
            .init("Underline", .label("Alpine lake", font: .underline)),
            .init("Strikethrough", .label("Alpine lake", font: .strike)),
            .init("Monospaced", .label("37.74° N 119.59° W", font: .code)),
            .init(
                "Inline link",
                .row([.label("See"), .label("trail notes", .actionTint, font: .underline)], spacing: 4)),
            .init("Highlighted", .row([.label("Alpine lake")], fill: .fillPrimary, padding: 3)),
            .init(
                "Selected",
                .row([.label("Alpine lake", .selectionForeground)], fill: .selectionBackground, padding: 3)),
            .init("Inverse", .row([.label("Alpine lake", .textInverse)], fill: .textPrimary, padding: 5)),
        ])

    static let fields = Self(
        "Text input",
        [
            .init("Plain", .stack([.label("Alpine lake"), .divider(.separatorStandard)], spacing: 2)),
            .init("Rounded border", .field(.label("Alpine lake"))),
            .init("Placeholder", .field(.label("Route name", .textPlaceholder))),
            .init("Hovered", .field(.label("Alpine lake"), .borderStrong)),
            .init(
                "Focused",
                .field(.row([.label("Alpine lake"), .label("│", .actionTint)], spacing: 0), .borderFocus)),
            .init(
                "Disabled", .stack([.label("Alpine lake", .textDisabled)], fill: .fillQuaternary, padding: 9)),
            .init("Secure", .field(.label("lock", "••••••••", .textPrimary))),
            .init("Search · Empty", .field(.label("magnifyingglass", "Search", .textPlaceholder))),
            .init(
                "Search · Active",
                .field(
                    .row([
                        .label("magnifyingglass", "Ridge", .textPrimary),
                        .icon("xmark.circle.fill", .textSecondary),
                    ]), .borderFocus)),
            .init("Text editor", .field(.label("Start before sunrise.\nBring a warm layer.\n"))),
            .init(
                "Invalid",
                .stack([
                    .field(.label("alex@"), .statusError),
                    .label("exclamationmark.circle", "Enter a valid email", .statusError, font: .caption),
                ])),
            .init(
                "Valid", .field(.label("checkmark.circle", "Name available", .statusSuccess), .statusSuccess)),
            .init("Token field", .field(.row([.chip("Hike"), .chip("Lake")]))),
            .init("Combo box", .field(.row([.label("Hiking"), .icon("chevron.down", .actionTint)]))),
            .init(
                "Digit entry",
                .row(
                    ["3", "9", "1", "–"].map {
                        .row([.label($0, font: .code)], border: .borderStandard, padding: 8)
                    })),
        ])
}

extension GalleryNode {
    static func icon(_ symbol: String, _ token: Token) -> Self { .label(symbol, "", token) }
    static func field(_ node: Self, _ edge: Token = .borderStandard) -> Self {
        .stack([node], fill: .surfacePrimary, border: edge, padding: 9)
    }
    static func chip(_ text: String) -> Self {
        .row([.label(text, .selectionForeground, font: .emphasis)], fill: .selectionBackground, padding: 6)
            .rounded(14)
    }
}
