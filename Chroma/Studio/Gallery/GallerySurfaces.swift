import ChromaCore

extension GallerySection {
    static let surfaces = Self(
        "Surfaces",
        [
            .init(
                "Card",
                .stack(
                    [
                        .label("mountain.2.fill", "North Ridge", .brandPrimary, font: .headline),
                        .label("6.4 km · Moderate", .textSecondary),
                    ], fill: .surfaceCard, border: .borderSubtle, padding: 12)),
            .init(
                "Group box",
                .stack(
                    [
                        .label("Privacy", font: .headline),
                        .stack(
                            [.label("lock", "Only me", .textPrimary)], fill: .surfaceSecondary, padding: 9),
                    ], fill: .surfaceContainer, padding: 12)),
            .init(
                "Standard backgrounds",
                .stack(
                    [
                        .label("Library"),
                        .stack(
                            [
                                .label("Favorites"),
                                .stack([.label("Lakes")], fill: .backgroundTertiary, padding: 9),
                            ], fill: .backgroundSecondary, padding: 9),
                    ], fill: .backgroundPrimary, padding: 9)),
            .init(
                "Grouped backgrounds",
                .stack(
                    [
                        .label("Library"),
                        .stack(
                            [
                                .label("Favorites"),
                                .stack([.label("Lakes")], fill: .backgroundGroupedTertiary, padding: 9),
                            ], fill: .backgroundGroupedSecondary, padding: 9),
                    ], fill: .backgroundGrouped, padding: 9)),
            .init(
                "Window",
                .stack(
                    [
                        .row(
                            [
                                .icon("xmark.circle.fill", .statusError),
                                .icon("minus.circle.fill", .statusWarning),
                                .icon("plus.circle.fill", .statusSuccess), .label("Trips", font: .headline),
                            ], fill: .surfaceSecondary, padding: 8), .label("New collection"),
                    ], fill: .surfacePrimary, border: .borderStandard, padding: 10)),
            .init(
                "Panel",
                .stack(
                    [
                        .label("Inspector", font: .headline), .divider(.separatorOpaque),
                        .label("No selection", .textSecondary),
                    ], fill: .surfaceElevated, border: .borderStrong, padding: 12)),
        ])
    static let presentations = Self(
        "Presentations",
        [
            .init(
                "Alert",
                .stack(
                    [
                        .label("Save changes?", font: .headline),
                        .label("Your route has changed.", .textSecondary),
                        .row([.label("Cancel", .actionTint), .label("Save", .actionTint, font: .bold)]),
                    ], fill: .surfaceElevated, padding: 14)),
            .init(
                "Action sheet",
                .stack(
                    [
                        .label("Share route", .actionTint), .divider(.separatorStandard),
                        .label("Remove", .actionDestructive), .divider(.separatorOpaque),
                        .label("Cancel", .actionTint, font: .bold),
                    ], fill: .surfaceElevated, padding: 12)),
            .init(
                "Sheet",
                .stack(
                    [
                        .bar(.fillPrimary, width: 36), .label("New list", font: .title),
                        .field(.label("List name", .textPlaceholder)), .label("Done", .textDisabled),
                    ], fill: .surfaceElevated, padding: 12)),
            .init(
                "Popover",
                .stack(
                    [
                        .icon("arrowtriangle.up.fill", .surfaceElevated),
                        .stack(
                            [
                                .label("Sort by", font: .headline),
                                .label("checkmark", "Distance", .actionTint), .label("Name"),
                            ], fill: .surfaceElevated, padding: 12),
                    ], spacing: 0)),
            .init(
                "Activity view",
                .stack(
                    [
                        .label("Share route", font: .headline),
                        .row([
                            .icon("message.fill", .statusSuccess), .icon("envelope.fill", .actionTint),
                            .icon("doc.on.doc", .textSecondary),
                        ]),
                    ], fill: .surfaceCard, padding: 12)),
            .init(
                "Tooltip",
                .row([.label("Add waypoint", .textInverse, font: .caption)], fill: .textPrimary, padding: 6)),
        ])
    static let feedback = Self(
        "Status and feedback",
        [
            .init(
                "Success banner",
                .stack(
                    [.label("checkmark.circle.fill", "Route saved", .statusSuccess)], fill: .fillQuaternary,
                    border: .statusSuccess, padding: 10)),
            .init(
                "Warning banner",
                .stack(
                    [.label("exclamationmark.triangle.fill", "Limited visibility", .statusWarning)],
                    fill: .fillQuaternary, border: .statusWarning, padding: 10)),
            .init(
                "Error banner",
                .stack(
                    [
                        .label("xmark.octagon.fill", "Sync failed", .statusError),
                        .label("Try again", .actionTint),
                    ], fill: .surfaceCard, border: .statusError, padding: 10)),
            .init(
                "Information banner",
                .stack(
                    [.label("info.circle.fill", "Offline map available", .statusInformation)],
                    fill: .surfaceCard, padding: 10)),
            .init(
                "Inline messages",
                .stack([
                    .label("checkmark", "Verified", .statusSuccess),
                    .label("exclamationmark.circle", "Check your email", .statusWarning),
                    .label("xmark", "Invalid code", .statusError),
                    .label("info.circle", "Six digits", .statusInformation),
                ])),
            .init(
                "Badges",
                .row([
                    .label("Updates"),
                    .row([.label("3", .textInverse, font: .caption)], fill: .statusError, padding: 5).rounded(
                        20), .chip("New"),
                ])),
        ])
    static let progress = Self(
        "Progress and adjustment",
        [
            .init(
                "Loading",
                .row([.icon("progress.indicator", .actionTint), .label("Downloading…", .textSecondary)])),
            .init(
                "Paused",
                .row(
                    [
                        .icon("pause.circle", .statusWarning), .bar(.actionPrimary, width: 72),
                        .bar(.fillSecondary, width: 44),
                    ], spacing: 2)),
            .init(
                "Complete",
                .row([.icon("checkmark.circle.fill", .statusSuccess), .bar(.statusSuccess, width: 136)])),
            .init(
                "Slider · Dragging",
                .row(
                    [
                        .bar(.actionTint, width: 80), .icon("circle.fill", .actionTint),
                        .bar(.fillSecondary, width: 56),
                    ], spacing: 0)),
            .init(
                "Slider · Disabled",
                .row(
                    [
                        .bar(.actionDisabled, width: 48), .icon("circle.fill", .textDisabled),
                        .bar(.fillQuaternary, width: 88),
                    ], spacing: 0)),
            .init(
                "Stepper · Minimum",
                .row(
                    [.icon("minus", .textDisabled), .label("0"), .icon("plus", .actionTint)],
                    fill: .fillTertiary, padding: 8)),
            .init(
                "Stepper · Maximum",
                .row(
                    [.icon("minus", .actionTint), .label("5"), .icon("plus", .textDisabled)],
                    fill: .fillTertiary, padding: 8)),
            .init(
                "Rating",
                .row(
                    [
                        .icon("star.fill", .brandAccent), .icon("star.fill", .brandAccent),
                        .icon("star.fill", .brandAccent), .icon("star.leadinghalf.filled", .brandAccent),
                        .icon("star", .textTertiary),
                    ], spacing: 3)),
            .init(
                "Bar chart",
                .stack([
                    .bar(.brandPrimary, width: 140), .bar(.brandSecondary, width: 104),
                    .bar(.brandTertiary, width: 60),
                ])),
        ])
    static let symbols = Self(
        "Symbols and brand",
        [
            .init(
                "SF Symbols · Outline",
                .row([
                    .icon("heart", .textPrimary), .icon("bookmark", .textSecondary),
                    .icon("bell", .textTertiary),
                ])),
            .init(
                "SF Symbols · Filled",
                .row([
                    .icon("heart.fill", .actionDestructive), .icon("bookmark.fill", .actionTint),
                    .icon("bell.fill", .brandAccent),
                ])),
            .init("Brand lockup", .label("mountain.2.fill", "Trailworks", .brandPrimary, font: .title)),
            .init(
                "Category labels",
                .stack([
                    .label("leaf.fill", "Forest", .brandSecondary),
                    .label("water.waves", "Water", .brandTertiary),
                    .label("sun.max.fill", "Sunrise", .brandAccent),
                    .label("moon.fill", "Night", .brandComplementary),
                ])),
        ])
    static let foundations = Self(
        "Borders, fills and separators",
        [
            .init("Subtle border", .field(.label("Summary"), .borderSubtle)),
            .init("Standard border", .field(.label("Summary"))),
            .init("Strong border", .field(.label("Summary"), .borderStrong)),
            .init("Focus ring", .field(.label("Summary"), .borderFocus)),
            .init("Primary fill", .stack([.label("Selected filter")], fill: .fillPrimary, padding: 8)),
            .init("Secondary fill", .stack([.label("Recent searches")], fill: .fillSecondary, padding: 8)),
            .init(
                "Tertiary fill",
                .stack(
                    [.label("magnifyingglass", "Search", .textPlaceholder)], fill: .fillTertiary, padding: 8)),
            .init(
                "Quaternary fill",
                .stack([.label("Draft", .textSecondary)], fill: .fillQuaternary, padding: 8)),
            .init(
                "Standard separator",
                .stack([.label("Distance"), .divider(.separatorStandard), .label("Elevation")])),
            .init(
                "Opaque separator",
                .stack([.label("Distance"), .divider(.separatorOpaque), .label("Elevation")])),
        ])
}
