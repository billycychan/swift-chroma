import ChromaCore

extension GallerySection {
    static let selection = Self(
        "Selection",
        [
            .init("Checkbox · Mixed", .label("minus.square.fill", "Some folders", .actionTint)),
            .init("Checkbox · Disabled", .label("checkmark.square.fill", "All folders", .textDisabled)),
            .init(
                "Radio · Selected and idle",
                .row([
                    .label("largecircle.fill.circle", "Map", .actionTint),
                    .label("circle", "List", .textSecondary),
                ])),
            .init(
                "Segmented · Selected",
                .row(
                    [.chip("Map"), .label("List"), .label("Grid", .textDisabled)], fill: .fillTertiary,
                    padding: 4)),
            .init(
                "Segmented · Focused", .row([.label("Map"), .chip("List")], border: .borderFocus, padding: 5)),
            .init(
                "Toggle · Off and on",
                .row([.icon("switch.2", .textTertiary), .icon("switch.2", .actionTint)])),
            .init(
                "Toggle · Pressed",
                .row(
                    [.label("star.fill", "Favorite", .actionOnSecondary)], fill: .actionSecondary, padding: 7)
            ),
            .init(
                "Multiple selection",
                .stack([
                    .label("checkmark.circle.fill", "Lakes", .actionTint),
                    .label("checkmark.circle.fill", "Forests", .actionTint),
                    .label("circle", "Cities", .textSecondary),
                ])),
        ])
    static let pickers = Self(
        "Pickers",
        [
            .init(
                "Inline",
                .stack([
                    .label("Walking"), .divider(.separatorStandard),
                    .label("checkmark", "Cycling", .actionTint),
                ])),
            .init(
                "Navigation link",
                .row([
                    .label("Activity"), .label("Cycling", .textSecondary),
                    .icon("chevron.right", .textTertiary),
                ])),
            .init(
                "Palette",
                .row([
                    .icon("circle.fill", .brandPrimary), .icon("checkmark.circle.fill", .brandSecondary),
                    .icon("circle.fill", .brandAccent),
                ])),
            .init(
                "Tabs",
                .row([
                    .stack([.label("Day", .actionTint), .divider(.actionTint)], spacing: 4),
                    .label("Week", .textSecondary), .label("Month", .textSecondary),
                ])),
            .init(
                "Wheel · UIKit",
                .stack([
                    .label("Monday", .textTertiary),
                    .stack([.label("Tuesday")], fill: .fillSecondary, padding: 5),
                    .label("Wednesday", .textTertiary),
                ])),
            .init("Multiple dates", .row([.label("12"), .chip("13"), .chip("14"), .label("15")])),
            .init(
                "Color well",
                .row(
                    [.icon("circle.fill", .brandPrimary), .label("Route color")], border: .borderStandard,
                    padding: 8)),
            .init(
                "Image well",
                .stack(
                    [.label("photo.badge.plus", "Add cover", .actionTint)], fill: .fillQuaternary,
                    border: .borderSubtle, padding: 18)),
            .init(
                "Disabled",
                .row(
                    [.label("Cycling", .textDisabled), .icon("chevron.up.chevron.down", .textDisabled)],
                    fill: .fillTertiary, padding: 7)),
        ])
    static let menus = Self(
        "Menus and actions",
        [
            .init(
                "Pull-down",
                .row(
                    [.label("Options"), .icon("chevron.down", .actionTint)], fill: .fillTertiary, padding: 7)),
            .init(
                "Context menu",
                .stack(
                    [
                        .label("doc.on.doc", "Duplicate", .textPrimary),
                        .stack(
                            [.label("pencil", "Rename", .selectionForeground)], fill: .selectionBackground,
                            padding: 5), .label("Archive", .textDisabled), .divider(.separatorStandard),
                        .label("trash", "Delete", .actionDestructive),
                    ], fill: .surfaceElevated, border: .borderSubtle, padding: 10)),
            .init(
                "Edit menu",
                .row(
                    [.label("Cut"), .label("Copy"), .label("Paste", .textDisabled)], fill: .surfaceElevated,
                    padding: 10)),
            .init(
                "Menu bar",
                .row(
                    [.label("Trails", font: .headline), .chip("File"), .label("Edit"), .label("View")],
                    fill: .backgroundSecondary, padding: 6)),
            .init("Submenu", .row([.label("Sort by"), .icon("chevron.right", .textSecondary)])),
            .init(
                "Quick actions",
                .stack(
                    [
                        .label("plus", "New route", .actionTint), .divider(.separatorStandard),
                        .label("location", "Nearby", .textPrimary),
                    ], fill: .surfaceCard, padding: 10)),
        ])
    static let navigation = Self(
        "Navigation",
        [
            .init(
                "Navigation bar · Inline",
                .row(
                    [
                        .label("chevron.left", "Back", .actionTint), .label("Routes", font: .headline),
                        .icon("plus", .actionTint),
                    ], fill: .backgroundSecondary, padding: 9)),
            .init(
                "Navigation bar · Large",
                .stack([
                    .label("Routes", font: .largeTitle),
                    .field(.label("magnifyingglass", "Search", .textPlaceholder)),
                ])),
            .init(
                "Tab bar",
                .row(
                    [.label("map.fill", "Map", .actionTint), .label("bookmark", "Saved", .textSecondary)],
                    fill: .surfaceElevated, padding: 10)),
            .init(
                "Toolbar",
                .row(
                    [
                        .icon("sidebar.left", .actionTint), .icon("chevron.left", .textDisabled),
                        .icon("chevron.right", .textPrimary), .icon("square.and.arrow.up", .actionTint),
                        .icon("ellipsis.circle", .actionTint),
                    ], fill: .surfaceSecondary, padding: 10)),
            .init(
                "Sidebar",
                .stack(
                    [
                        .label("Library", .textSecondary, font: .caption),
                        .stack(
                            [.label("folder.fill", "Routes", .selectionForeground)],
                            fill: .selectionBackground, padding: 6),
                        .label("star", "Favorites", .textPrimary),
                    ], fill: .backgroundSecondary, padding: 9)),
            .init(
                "Breadcrumbs",
                .row(
                    [
                        .label("Home", .actionTint), .icon("chevron.right", .textTertiary),
                        .label("Trails", .actionTint), .icon("chevron.right", .textTertiary), .label("Lake"),
                    ], spacing: 5)),
            .init(
                "Page control",
                .row(
                    [
                        .icon("circle.fill", .fillPrimary), .icon("circle.fill", .actionTint),
                        .icon("circle.fill", .fillPrimary),
                    ], spacing: 5)),
            .init(
                "Split view",
                .row([
                    .stack([.chip("Trips"), .label("Maps")], fill: .backgroundSecondary, padding: 6),
                    .stack([.label("Alps", font: .headline), .label("4 days", .textSecondary)]),
                ])),
        ])
    static let lists = Self(
        "Lists and tables",
        [
            .init("Plain", .stack([.label("Summit"), .divider(.separatorStandard), .label("Lake")])),
            .init(
                "Inset",
                .stack([.label("Summit"), .divider(.separatorStandard), .label("Lake")], padding: 12)),
            .init(
                "Grouped",
                .stack(
                    [
                        .label("Saved", .textSecondary, font: .caption),
                        .stack(
                            [.label("Summit"), .divider(.separatorStandard), .label("Lake")],
                            fill: .backgroundGroupedSecondary, padding: 9
                        ).rounded(0),
                    ], fill: .backgroundGrouped)),
            .init(
                "Inset grouped",
                .stack(
                    [
                        .label("Saved", .textSecondary, font: .caption),
                        .stack(
                            [.label("Summit"), .divider(.separatorStandard), .label("Lake")],
                            fill: .backgroundGroupedSecondary, padding: 9),
                    ], fill: .backgroundGrouped, padding: 12)),
            .init(
                "Bordered · Alternating",
                .stack(
                    [
                        .row([.label("Trail", font: .headline), .icon("chevron.up", .textSecondary)]),
                        .stack([.label("Summit    8 km")], fill: .fillQuaternary, padding: 5),
                        .label("Lake          4 km"),
                    ], border: .borderStandard, padding: 9)),
            .init(
                "Row states",
                .stack([
                    .stack([.label("Hovered")], fill: .fillTertiary, padding: 6),
                    .stack(
                        [.label("Selected", .selectionForeground)], fill: .selectionBackground, padding: 6),
                    .stack([.label("Focused")], border: .borderFocus, padding: 6),
                    .label("Unavailable", .textDisabled),
                ])),
            .init(
                "Swipe actions",
                .row([
                    .label("Lake"),
                    .row([.icon("archivebox", .actionOnPrimary)], fill: .actionPrimary, padding: 8),
                    .row([.icon("trash", .textInverse)], fill: .actionDestructive, padding: 8),
                ])),
            .init(
                "Editing",
                .row([
                    .icon("minus.circle.fill", .actionDestructive), .label("Lake"),
                    .icon("line.3.horizontal", .textTertiary),
                ])),
        ])
    static let collections = Self(
        "Collections and outlines",
        [
            .init(
                "Grid · Selected",
                .row([
                    .stack(
                        [.icon("mountain.2", .selectionForeground), .label("Peaks", .selectionForeground)],
                        fill: .selectionBackground, padding: 12),
                    .stack(
                        [.icon("water.waves", .brandSecondary), .label("Lakes")], fill: .surfaceCard,
                        padding: 12),
                ])),
            .init("Disclosure · Collapsed", .label("chevron.right", "Favorites", .textPrimary)),
            .init(
                "Disclosure · Expanded",
                .stack([
                    .label("chevron.down", "Favorites", .textPrimary),
                    .row([.label("star", "Lake", .brandAccent)], padding: 9),
                ])),
            .init(
                "Outline",
                .stack([
                    .label("chevron.down", "Europe", .textPrimary),
                    .row([.label("chevron.right", "Italy", .textSecondary)], padding: 8), .chip("France"),
                ])),
            .init(
                "Column view",
                .row([
                    .chip("Europe"), .icon("chevron.right", .textSecondary),
                    .stack([.label("Italy"), .label("France")]),
                ])),
            .init(
                "Empty view",
                .stack([
                    .icon("map", .textTertiary), .label("No routes", font: .headline),
                    .label("Add a route to begin.", .textSecondary),
                ])),
        ])
}

extension GallerySection {
    static let controlStates = Self(
        "Control states",
        ControlFamily.allCases.flatMap { family in
            ControlState.allCases.map { state in
                GallerySample("\(family.rawValue) · \(state.rawValue)", family.example(state))
            }
        })

    private enum ControlState: String, CaseIterable {
        case normal = "Default"
        case hover = "Hovered"
        case pressed = "Pressed"
        case focus = "Focused"
        case selected = "Selected"
        case disabled = "Disabled"
    }

    private enum ControlFamily: String, CaseIterable {
        case checkbox = "Checkbox"
        case radio = "Radio"
        case segment = "Segment"
        case tab = "Tab"
        case menu = "Menu item"
        case sidebar = "Sidebar row"
        case link = "Link"
        case disclosure = "Disclosure"

        func example(_ state: ControlState) -> GalleryNode {
            let selected = state == .selected
            let fill: Token? =
                switch state {
                case .hover: .fillTertiary
                case .pressed: .fillPrimary
                case .selected: .selectionBackground
                default: nil
                }
            let ink: Token =
                switch state {
                case .disabled: .textDisabled
                case .selected: .selectionForeground
                default: self == .link ? .actionTint : .textPrimary
                }
            let content: GalleryNode =
                switch self {
                case .checkbox: .label(selected ? "checkmark.square.fill" : "square", "Offline maps", ink)
                case .radio: .label(selected ? "largecircle.fill.circle" : "circle", "Walking", ink)
                case .segment: .label("Day", ink, font: .emphasis)
                case .tab: .label(selected ? "map.fill" : "map", "Map", ink)
                case .menu: .label(selected ? "checkmark" : "arrow.up", "Newest first", ink)
                case .sidebar: .label(selected ? "folder.fill" : "folder", "Trips", ink)
                case .link: .label("Trail guide", ink, font: state == .hover || selected ? .underline : .body)
                case .disclosure: .label(selected ? "chevron.down" : "chevron.right", "Details", ink)
                }
            let item = GalleryNode.row(
                [content], fill: fill, border: state == .focus ? .borderFocus : nil, padding: 7)
            if self == .segment {
                return .row(
                    [item, .label("Week", .textSecondary), .label("Year", .textSecondary)],
                    fill: .fillQuaternary, padding: 4)
            }
            if self == .disclosure && selected {
                return .stack([item, .label("4.2 km · 3 stops", .textSecondary)])
            }
            return item
        }
    }
}
