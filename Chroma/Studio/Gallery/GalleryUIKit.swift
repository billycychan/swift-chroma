import ChromaCore

extension GallerySection {
    static let cells = Self(
        "UIKit cells and headers",
        [
            .init("Default", .label("map", "Routes", .textPrimary)),
            .init("Value 1", .row([.label("Distance"), .label("8 km", .textSecondary)])),
            .init("Value 2", .row([.label("work", .actionTint, font: .emphasis), .label("Alex Morgan")])),
            .init(
                "Subtitle",
                .row([
                    .icon("map", .actionTint),
                    .stack(
                        [.label("Ridge"), .label("8 km · Moderate", .textSecondary, font: .caption)],
                        spacing: 3),
                ])),
            .init(
                "Sidebar",
                .stack([.label("folder", "Trips", .actionTint)], fill: .backgroundSecondary, padding: 8)),
            .init(
                "Sidebar subtitle",
                .stack(
                    [
                        .label("folder", "Trips", .actionTint),
                        .label("12 items", .textSecondary, font: .caption),
                    ], fill: .backgroundSecondary, padding: 8, spacing: 3)),
            .init(
                "Accompanied sidebar",
                .row(
                    [
                        .icon("folder.fill", .actionTint), .label("Trips"),
                        .icon("chevron.right", .textTertiary),
                    ], fill: .surfaceSecondary, padding: 9)),
            .init(
                "Accompanied sidebar subtitle",
                .row(
                    [
                        .icon("folder.fill", .actionTint),
                        .stack(
                            [.label("Trips"), .label("12 items", .textSecondary, font: .caption)], spacing: 2),
                        .icon("chevron.right", .textTertiary),
                    ], fill: .surfaceSecondary, padding: 9)),
            .init(
                "Plain header",
                .stack([.label("Favorites", font: .headline), .divider(.separatorOpaque)], spacing: 4)),
            .init(
                "Plain footer",
                .stack(
                    [.divider(.separatorStandard), .label("3 routes", .textSecondary, font: .footnote)],
                    spacing: 4)),
            .init(
                "Grouped header",
                .stack(
                    [.label("FAVORITES", .textSecondary, font: .caption)], fill: .backgroundGrouped,
                    padding: 9)),
            .init(
                "Grouped footer",
                .stack(
                    [.label("Available offline", .textSecondary, font: .footnote)], fill: .backgroundGrouped,
                    padding: 9)),
            .init(
                "Prominent inset header",
                .stack([.label("Favorites", font: .heading)], fill: .backgroundGrouped, padding: 12)),
            .init(
                "Extra prominent inset header",
                .stack([.label("Favorites", font: .title)], fill: .backgroundGrouped, padding: 12)),
            .init(
                "Sidebar header",
                .row([
                    .label("Library", .textSecondary, font: .emphasis), .icon("chevron.down", .textTertiary),
                ])),
        ])

    static let accessories = Self(
        "Cell accessories",
        [
            .init("None", .label("Routes")),
            .init("Disclosure indicator", .row([.label("Routes"), .icon("chevron.right", .textTertiary)])),
            .init(
                "Detail disclosure",
                .row([
                    .label("Routes"), .icon("info.circle", .actionTint),
                    .icon("chevron.right", .textTertiary),
                ])),
            .init("Detail", .row([.label("Routes"), .icon("info.circle", .actionTint)])),
            .init("Checkmark", .row([.label("Routes"), .icon("checkmark", .actionTint)])),
            .init("Outline disclosure", .row([.icon("chevron.down", .actionTint), .label("Routes")])),
            .init(
                "Pop-up menu",
                .row([
                    .label("Sort"), .label("Date", .textSecondary),
                    .icon("chevron.up.chevron.down", .actionTint),
                ])),
            .init("Delete", .label("minus.circle.fill", "Routes", .actionDestructive)),
            .init("Insert", .label("plus.circle.fill", "New route", .statusSuccess)),
            .init("Reorder", .row([.label("Routes"), .icon("line.3.horizontal", .textTertiary)])),
            .init("Multiselect", .row([.icon("checkmark.circle.fill", .actionTint), .label("Routes")])),
            .init("Label", .row([.label("Routes"), .label("12", .textSecondary)])),
            .init("Custom view", .row([.label("Routes"), .chip("New")])),
        ])

    static let cellStates = Self(
        "Cell states",
        [
            .init("Highlighted", .stack([.label("Ridge")], fill: .fillSecondary, padding: 9)),
            .init(
                "Selected",
                .stack([.label("Ridge", .selectionForeground)], fill: .selectionBackground, padding: 9)),
            .init(
                "Selected and focused",
                .stack(
                    [.label("Ridge", .selectionForeground)], fill: .selectionBackground, border: .borderFocus,
                    padding: 9)),
            .init("Disabled", .stack([.label("Ridge", .textDisabled)], fill: .fillQuaternary, padding: 9)),
            .init("Pinned", .label("pin.fill", "Ridge", .brandAccent)),
            .init(
                "Editing",
                .row([
                    .icon("minus.circle.fill", .actionDestructive), .label("Ridge"),
                    .icon("line.3.horizontal", .textSecondary),
                ])),
            .init(
                "Swiped",
                .row([
                    .label("Ridge"),
                    .row([.label("Delete", .textInverse)], fill: .actionDestructive, padding: 8),
                ])),
            .init(
                "Expanded",
                .stack([
                    .label("chevron.down", "Ridge", .textPrimary), .label("8 km · Moderate", .textSecondary),
                ])),
            .init(
                "Reordering",
                .stack(
                    [.label("line.3.horizontal", "Ridge", .textPrimary)], fill: .surfaceElevated,
                    border: .borderStrong, padding: 8)),
            .init(
                "Dragging",
                .row(
                    [.label("hand.draw", "Ridge", .actionTint)], fill: .surfaceCard, border: .borderSubtle,
                    padding: 8)),
            .init(
                "Drop target",
                .stack(
                    [.label("Ridge"), .divider(.actionTint), .label("Valley")], border: .borderFocus,
                    padding: 8)),
            .init(
                "Drop into",
                .stack(
                    [.label("folder.badge.plus", "Trips", .actionTint)], fill: .fillTertiary,
                    border: .actionTint, padding: 9)),
        ])

    static let search = Self(
        "Search and editing",
        [
            .init("Default search bar", .field(.label("magnifyingglass", "Search", .textPlaceholder))),
            .init(
                "Prominent",
                .stack(
                    [.field(.label("magnifyingglass", "Search", .textPlaceholder))],
                    fill: .backgroundSecondary, padding: 9)),
            .init(
                "Minimal",
                .stack(
                    [.label("magnifyingglass", "Search", .textPlaceholder)], fill: .fillTertiary, padding: 7
                ).rounded(18)),
            .init(
                "Cancel button",
                .row([
                    .field(.label("magnifyingglass", "Lake", .textPrimary), .borderFocus),
                    .label("Cancel", .actionTint),
                ])),
            .init(
                "Bookmarks",
                .field(
                    .row([.label("magnifyingglass", "Search", .textPlaceholder), .icon("book", .actionTint)]))
            ),
            .init(
                "Results list",
                .field(
                    .row([.label("magnifyingglass", "Lake", .textPrimary), .icon("list.bullet", .actionTint)])
                )),
            .init(
                "Scope bar",
                .stack([
                    .field(.label("magnifyingglass", "Lake", .textPrimary)),
                    .row([.chip("All"), .label("Nearby"), .label("Saved")]),
                ])),
            .init(
                "Selected token",
                .field(.row([.chip("Hiking"), .label("Lake"), .icon("xmark.circle.fill", .textTertiary)]))),
            .init(
                "Suggestions",
                .stack(
                    [
                        .label("clock", "Lake trail", .textSecondary), .divider(.separatorStandard),
                        .label("magnifyingglass", "Lake loop", .actionTint),
                    ], fill: .surfaceElevated, padding: 8)),
            .init(
                "No results",
                .stack([
                    .label("magnifyingglass", "No matches", .textSecondary),
                    .label("Clear filters", .actionTint),
                ])),
            .init("Line border", .field(.label("Trail name")).rounded(0)),
            .init(
                "Bezel border",
                .stack(
                    [.field(.label("Trail name"), .borderSubtle).rounded(2)], fill: .fillSecondary,
                    border: .borderStrong, padding: 2
                ).rounded(3)),
            .init(
                "Clear while editing",
                .field(.row([.label("North"), .icon("xmark.circle.fill", .textSecondary)]), .borderFocus)),
            .init("Text selection", .field(.row([.label("North"), .chip("Ridge")]), .borderFocus)),
            .init("Read only", .field(.label("lock", "Locked note", .textSecondary), .borderSubtle)),
        ])

    static let dates = Self(
        "Dates and calendars",
        [
            .init("Date and time", .row([.chip("Jun 15"), .chip("09:30")])),
            .init(
                "Year and month",
                .row([.label("June", font: .headline), .label("2026"), .icon("chevron.down", .actionTint)])),
            .init(
                "Countdown timer",
                .row([
                    .label("1", font: .title), .label("hour", .textSecondary), .label("30", font: .title),
                    .label("min", .textSecondary),
                ])),
            .init(
                "Wheels",
                .stack([
                    .label("Mon  14    09   25", .textTertiary, font: .code),
                    .row([.label("Tue  15    10   30", font: .code)], fill: .fillSecondary, padding: 6),
                    .label("Wed  16    11   35", .textTertiary, font: .code),
                ])),
            .init(
                "Inline · Today and selected",
                .stack([
                    .label("June 2026", font: .headline),
                    .row([
                        .label("14", .textDisabled), .label("15", .actionTint), .chip("16"), .label("17"),
                        .label("18"),
                    ]),
                ])),
            .init(
                "Calendar · Decorations",
                .row([
                    .stack([.label("14"), .icon("circle.fill", .brandAccent)], spacing: 2),
                    .stack([.label("15"), .icon("star.fill", .brandSecondary)], spacing: 2),
                    .stack([.label("16"), .icon("flag.fill", .statusError)], spacing: 2),
                ])),
            .init(
                "Calendar · Multiple selection", .row([.chip("14"), .label("15"), .chip("16"), .chip("17")])),
            .init(
                "Unavailable range",
                .row([.label("14", .textDisabled), .label("15", .textDisabled), .label("16"), .label("17")])),
        ])

    static let indicators = Self(
        "Page, scroll and refresh",
        [
            .init(
                "Page · Automatic",
                .row([
                    .icon("circle.fill", .fillPrimary), .icon("circle.fill", .actionTint),
                    .icon("circle.fill", .fillPrimary),
                ])),
            .init(
                "Page · Prominent",
                .row(
                    [
                        .icon("circle.fill", .textSecondary), .icon("circle.fill", .actionTint),
                        .icon("circle.fill", .textSecondary),
                    ], fill: .fillSecondary, padding: 8
                ).rounded(20)),
            .init(
                "Page · Minimal",
                .row([
                    .icon("circle", .textTertiary), .icon("circle.fill", .actionTint),
                    .icon("circle", .textTertiary),
                ])),
            .init(
                "Page · Custom indicator",
                .row([
                    .icon("house.fill", .actionTint), .icon("circle.fill", .fillPrimary),
                    .icon("circle.fill", .fillPrimary),
                ])),
            .init(
                "Page · Scrubbing",
                .row(
                    [
                        .icon("circle.fill", .fillPrimary), .bar(.actionTint, width: 28),
                        .icon("circle.fill", .fillPrimary),
                    ], fill: .fillTertiary, padding: 8)),
            .init(
                "Scroll indicator",
                .stack(
                    [.label("Panorama", .textSecondary), .bar(.fillPrimary, width: 64)],
                    fill: .surfaceContainer, padding: 8)),
            .init("Pull to refresh", .label("arrow.down", "Pull to refresh", .textSecondary)),
            .init("Refresh active", .label("progress.indicator", "Refreshing…", .actionTint)),
            .init("Updated", .label("checkmark", "Just updated", .statusSuccess)),
            .init(
                "Progress · Bar",
                .row([.bar(.actionTint, width: 95), .bar(.fillTertiary, width: 50)], spacing: 0)),
            .init(
                "Progress · Failed",
                .row([
                    .icon("exclamationmark.circle", .statusError), .bar(.statusError, width: 90),
                    .label("Retry", .actionTint),
                ])),
            .init(
                "Content unavailable · Loading",
                .stack([
                    .bar(.fillSecondary, width: 112), .bar(.fillTertiary, width: 74),
                    .label("Loading routes…", .textSecondary),
                ])),
        ])
}

extension GallerySection {
    static let adjustments = Self(
        "Sliders and steppers",
        [
            .init(
                "Slider · Minimum",
                .row([.icon("circle.fill", .actionTint), .bar(.fillSecondary, width: 130)], spacing: 0)),
            .init(
                "Slider · Maximum",
                .row([.bar(.actionTint, width: 130), .icon("circle.fill", .actionTint)], spacing: 0)),
            .init(
                "Slider · End images",
                .row(
                    [
                        .icon("speaker.fill", .textSecondary), .bar(.actionTint, width: 50),
                        .icon("circle.fill", .actionTint), .bar(.fillTertiary, width: 45),
                        .icon("speaker.wave.3.fill", .textSecondary),
                    ], spacing: 3)),
            .init(
                "Slider · Neutral value",
                .row(
                    [
                        .bar(.fillSecondary, width: 60), .label("│", .borderStrong),
                        .bar(.actionTint, width: 28), .icon("circle.fill", .actionTint),
                        .bar(.fillSecondary, width: 22),
                    ], spacing: 0)),
            .init(
                "Slider · Enabled range",
                .row(
                    [
                        .bar(.actionDisabled, width: 22), .bar(.actionTint, width: 48),
                        .icon("circle.fill", .actionTint), .bar(.fillSecondary, width: 48),
                        .bar(.actionDisabled, width: 22),
                    ], spacing: 1)),
            .init(
                "Slider · Tick marks",
                .row(
                    [
                        .bar(.actionTint, width: 38), .icon("circle.fill", .actionTint),
                        .bar(.actionTint, width: 38), .icon("circle.fill", .actionTint),
                        .bar(.fillSecondary, width: 38),
                    ], spacing: 0)),
            .init(
                "Slider · Focused",
                .row(
                    [
                        .bar(.actionTint, width: 64), .icon("circle.fill", .actionTint),
                        .bar(.fillSecondary, width: 64),
                    ], border: .borderFocus, padding: 7, spacing: 0)),
            .init(
                "Stepper · Decrement pressed",
                .row(
                    [
                        .row([.icon("minus", .actionOnPrimary)], fill: .actionPrimary, padding: 6),
                        .label("3"), .icon("plus", .actionTint),
                    ], fill: .fillTertiary, padding: 6)),
            .init(
                "Stepper · Increment pressed",
                .row(
                    [
                        .icon("minus", .actionTint), .label("3"),
                        .row([.icon("plus", .actionOnPrimary)], fill: .actionPrimary, padding: 6),
                    ], fill: .fillTertiary, padding: 6)),
            .init(
                "Stepper · Focused",
                .row(
                    [.icon("minus", .actionTint), .label("3"), .icon("plus", .actionTint)],
                    border: .borderFocus, padding: 8)),
            .init(
                "Stepper · Custom images",
                .row(
                    [
                        .icon("textformat.size.smaller", .actionTint), .label("14 pt"),
                        .icon("textformat.size.larger", .actionTint),
                    ], fill: .surfaceCard, border: .borderSubtle, padding: 8)),
        ])

    static let inputVariants = Self(
        "Switches, segments and paste",
        [
            .init("Switch · On", .switchTrack(on: true)),
            .init("Switch · Off", .switchTrack(on: false)),
            .init("Switch · Disabled on", .switchTrack(on: true, disabled: true)),
            .init("Switch · Disabled off", .switchTrack(on: false, disabled: true)),
            .init(
                "Switch · Focused",
                .row([.switchTrack(on: true)], border: .borderFocus, padding: 3).rounded(24)),
            .init(
                "Switch · Pressed",
                .row([.bar(.actionOnSecondary, width: 26)], fill: .actionSecondary, padding: 7).rounded(20)),
            .init("Checkbox · Off", .label("square", "Sync", .textSecondary)),
            .init("Checkbox · On", .label("checkmark.square.fill", "Sync", .actionTint)),
            .init(
                "Segments · No selection",
                .row([.label("Day"), .label("Week"), .label("Month")], fill: .fillTertiary, padding: 7)),
            .init(
                "Segments · Momentary press",
                .row(
                    [
                        .icon("bold", .textPrimary),
                        .row([.icon("italic", .actionOnPrimary)], fill: .actionPrimary, padding: 5),
                        .icon("underline", .textPrimary),
                    ], fill: .fillSecondary, padding: 4)),
            .init(
                "Segments · Icons",
                .row(
                    [
                        .icon("list.bullet", .textSecondary),
                        .row(
                            [.icon("square.grid.2x2", .selectionForeground)], fill: .selectionBackground,
                            padding: 5), .icon("map", .textSecondary),
                    ], fill: .fillTertiary, padding: 4)),
            .init(
                "Segments · Disabled",
                .row(
                    [
                        .label("Day", .textDisabled), .label("Week", .textDisabled),
                        .label("Month", .textDisabled),
                    ], fill: .fillQuaternary, padding: 7)),
            .init(
                "Paste · Icon and label",
                .row(
                    [.label("doc.on.clipboard", "Paste", .actionOnPrimary)], fill: .actionPrimary, padding: 8)
            ),
            .init(
                "Paste · Icon only",
                .row([.icon("doc.on.clipboard", .actionOnPrimary)], fill: .actionPrimary, padding: 8)),
            .init(
                "Paste · Label only",
                .row([.label("Paste", .actionOnPrimary)], fill: .actionPrimary, padding: 8)),
            .init(
                "Paste · Arrow and label",
                .row([.label("arrow.down", "Paste", .actionOnPrimary)], fill: .actionPrimary, padding: 8)),
        ])
}

extension GalleryNode {
    static func switchTrack(on: Bool, disabled: Bool = false) -> Self {
        let thumb = Self.icon(
            "circle.fill", disabled ? .textDisabled : on ? .actionOnPrimary : .surfacePrimary)
        let track: Token = disabled ? .actionDisabled : on ? .actionPrimary : .fillPrimary
        let space = Self.bar(track, width: 15)
        return .row(on ? [space, thumb] : [thumb, space], fill: track, padding: 4, spacing: 0).rounded(22)
    }
}
