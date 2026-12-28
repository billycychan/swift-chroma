import ChromaCore
import SwiftUI

enum GalleryReference: String, CaseIterable {
    case accessory = "Accessory bar"
    case accessoryAction = "Accessory bar action"
    case cancel = "Cancel role"
    case confirm = "Confirm role"
    case close = "Close role"
    case destructive = "Destructive role"
    case fitted = "Fitted button"
    case flexible = "Flexible button"
    case plainEditor = "Plain editor"
    case automaticEditor = "Automatic editor"
    case field = "Bordered field · Square before macOS 27"
    case picker = "Inline picker"
    case color = "Color picker"
    case automatic = "Automatic menu"
    case menu = "Button menu"
    case group = "Control group"
    case compact = "Compact menu group"
    case groupMenu = "Menu group"
    case nav = "Navigation group"
    case palette = "Palette group"
    case box = "Group box"
    case disclosure = "Disclosure group"
    case labeled = "Labeled content"
    case icon = "Icon only"
    case title = "Title only"
    case both = "Title and icon"
    case monochrome = "Monochrome"
    case hierarchical = "Hierarchical"
    case symbolPalette = "Palette symbol"
    case multicolor = "Multicolor"
    case variants = "Symbol variants"
    case sizes = "Image scales"
    case form = "Automatic form"
    case columns = "Columns form"
    case grouped = "Grouped form"
    case small = "Small activity"
    case large = "Large activity"
    case disabledSlider = "Disabled slider"
    case disabledStep = "Disabled stepper"
    case disabledPicker = "Disabled picker"
    case mixed = "Mixed checkbox"
    case disabledCheck = "Disabled checkbox"
    case disabledField = "Disabled text field"

    @MainActor @ViewBuilder func preview(tint: Color) -> some View {
        switch self {
        case .accessory: Button("All") {}.buttonStyle(.accessoryBar)
        case .accessoryAction: Button("Filter") {}.buttonStyle(.accessoryBarAction)
        case .cancel: Button("Cancel", role: .cancel) {}.buttonStyle(.bordered)
        case .confirm: Button("Save", role: .confirm) {}.buttonStyle(.borderedProminent)
        case .close: Button("Close", role: .close) {}.buttonStyle(.bordered)
        case .destructive: Button("Delete", role: .destructive) {}.buttonStyle(.bordered)
        case .fitted: Button("Save") {}.buttonStyle(.borderedProminent).buttonSizing(.fitted)
        case .flexible: Button("Save") {}.buttonStyle(.borderedProminent).buttonSizing(.flexible)
        case .plainEditor: editor.textEditorStyle(.plain)

        case .automaticEditor: editor.textEditorStyle(.automatic)
        case .field:
            if #available(macOS 27, *) {
                TextField("Route", text: .constant("Alpine lake")).textFieldStyle(.bordered)
            } else {
                TextField("Route", text: .constant("Alpine lake")).textFieldStyle(.squareBorder)
            }
        case .picker: options.pickerStyle(.inline)
        case .color: ColorPicker("Route color", selection: .constant(tint))
        case .automatic: actions.menuStyle(.automatic)
        case .menu: actions.menuStyle(.button)
        case .group: controls.controlGroupStyle(.automatic)
        case .compact: controls.controlGroupStyle(.compactMenu)
        case .groupMenu: controls.controlGroupStyle(.menu)
        case .nav: controls.controlGroupStyle(.navigation)
        case .palette: controls.controlGroupStyle(.palette)
        case .box: GroupBox("Trip") { Label("Lake trail", systemImage: "map") }
        case .disclosure: DisclosureGroup("Route", isExpanded: .constant(true)) { Text("Lake trail") }
        case .labeled: LabeledContent("Distance", value: "8 km")
        case .icon: label.labelStyle(.iconOnly)
        case .title: label.labelStyle(.titleOnly)
        case .both: label.labelStyle(.titleAndIcon)
        case .monochrome: symbol.symbolRenderingMode(.monochrome).foregroundStyle(tint)
        case .hierarchical: symbol.symbolRenderingMode(.hierarchical).foregroundStyle(tint)
        case .symbolPalette: symbol.symbolRenderingMode(.palette).foregroundStyle(tint, tint.opacity(0.45))
        case .multicolor: symbol.symbolRenderingMode(.multicolor)
        case .variants:
            HStack {
                star
                star.symbolVariant(.fill)
                star.symbolVariant(.circle)
                star.symbolVariant(.square)
                star.symbolVariant(.slash)
            }.foregroundStyle(tint)
        case .sizes:
            HStack {
                star.imageScale(.small)
                star.imageScale(.medium)
                star.imageScale(.large)
            }.foregroundStyle(tint)
        case .form: formView.formStyle(.automatic)
        case .columns: formView.formStyle(.columns)
        case .grouped: formView.formStyle(.grouped).scrollDisabled(true)
        case .small: ProgressView().controlSize(.mini)
        case .large: ProgressView().controlSize(.large)
        case .disabledSlider: Slider(value: .constant(0.5)).disabled(true)
        case .disabledStep: Stepper("2 nights", value: .constant(2)).disabled(true)
        case .disabledPicker: options.pickerStyle(.segmented).disabled(true)
        case .mixed:
            Toggle("Folders", sources: [Binding.constant(true), Binding.constant(false)], isOn: \.self)
                .toggleStyle(.checkbox)
        case .disabledCheck: Toggle("Sync", isOn: .constant(true)).toggleStyle(.checkbox).disabled(true)
        case .disabledField: TextField("Name", text: .constant("Lake trail")).disabled(true)
        }
    }
    @MainActor private var formView: some View {
        Form {
            LabeledContent("Name", value: "Ridge")
            Toggle("Share", isOn: .constant(true))
        }.frame(height: 115)
    }
    @MainActor private var editor: some View {
        TextEditor(text: .constant("Day 1\nFollow the ridge.")).frame(height: 52)
    }
    @MainActor private var options: some View {
        Picker("View", selection: .constant(0)) {
            Text("Map").tag(0)
            Text("List").tag(1)
        }.labelsHidden()
    }
    @MainActor private var actions: some View {
        Menu("Options") {
            Button("Save") {}
            Button("Share") {}
        }
    }
    @MainActor private var controls: some View {
        ControlGroup {
            Button("Previous", systemImage: "chevron.left") {}
            Button("Next", systemImage: "chevron.right") {}
        } label: {
            Text("Pages")
        }
        .labelStyle(.iconOnly)
    }
    @MainActor private var label: some View {
        Label("Saved", systemImage: "bookmark.fill").foregroundStyle(.tint)
    }
    @MainActor private var symbol: some View { Image(systemName: "cloud.sun.fill").font(.largeTitle) }
    @MainActor private var star: some View { Image(systemName: "star") }
}

extension GallerySection {
    static let references = Self(
        "Native SwiftUI styles · macOS",
        GalleryReference.allCases.map {
            GallerySample($0.rawValue, .init(content: .reference($0)))
        })
}

extension GallerySection {
    private static let typeStyles: [(String, GalleryNode.FontStyle)] = [
        ("Ultra light", .ultraLight), ("Thin", .thin), ("Light", .light), ("Regular", .body),
        ("Medium", .medium),
        ("Semibold", .semibold), ("Bold", .bold), ("Heavy", .heavy), ("Black", .black),
        ("Rounded", .rounded), ("Serif", .serif), ("Monospaced digits", .digits),
        ("Compressed", .compressed), ("Condensed", .condensed), ("Expanded", .expanded),
        ("Underline · Dot", .dotted), ("Underline · Dash", .dashed), ("Underline · Dash dot", .dashDot),
        ("Underline · Dash dot dot", .dashDotDot), ("Strike · Dot", .strikeDot),
        ("Strike · Dash", .strikeDash),
        ("Strike · Dash dot", .strikeDashDot), ("Strike · Dash dot dot", .strikeDashDotDot),
    ]
    static let typeDetails = Self(
        "Weights, widths and decoration",
        typeStyles.map { title, style in
            GallerySample(title, .label("Summit · 1,245 m", font: style))
        })

    static let layouts = Self(
        "Tabs, tables and split views",
        [
            .init(
                "Tab bar only",
                .row(
                    [.label("map", "Map", .actionTint), .label("book", "Guide", .textSecondary)],
                    fill: .surfaceSecondary, padding: 9)),
            .init(
                "Grouped tabs",
                .row(
                    [.chip("Map"), .label("Guide"), .icon("magnifyingglass", .actionTint)],
                    fill: .fillTertiary, padding: 6
                ).rounded(20)),
            .init(
                "Sidebar adaptable",
                .row([
                    .stack(
                        [.icon("map.fill", .actionTint), .icon("book", .textSecondary)],
                        fill: .backgroundSecondary, padding: 8), .label("Lake district", font: .heading),
                ])),
            .init(
                "Page tabs",
                .stack(
                    [
                        .label("mountain.2", "High peaks", .brandPrimary, font: .title),
                        .row([
                            .bar(.actionTint, width: 20), .bar(.fillSecondary, width: 8),
                            .bar(.fillSecondary, width: 8),
                        ]),
                    ], fill: .surfaceCard, padding: 12)),
            .init(
                "Balanced split",
                .row([
                    .stack([.label("Places"), .chip("Lake")], fill: .surfaceSecondary, padding: 8),
                    .stack(
                        [.label("Route"), .label("8 km", .textSecondary)], fill: .surfacePrimary, padding: 8),
                ])),
            .init(
                "Prominent detail",
                .row([
                    .icon("sidebar.left", .actionTint),
                    .stack(
                        [.label("Lake", font: .title), .label("8 km", .textSecondary)], fill: .surfaceCard,
                        padding: 12),
                ])),
            .init(
                "Inset table",
                .stack(
                    [
                        .row([.label("Name", font: .headline), .label("Length", font: .headline)]),
                        .divider(.separatorStandard), .row([.label("Lake"), .label("8 km", .textSecondary)]),
                    ], padding: 10)),
            .init(
                "Bordered table",
                .stack(
                    [
                        .label("Name", font: .headline), .divider(.separatorOpaque), .label("Lake"),
                        .label("Ridge"),
                    ], border: .borderStandard, padding: 10)),
            .init(
                "Sorted descending",
                .row(
                    [.label("Length", font: .headline), .icon("chevron.down", .actionTint)],
                    fill: .fillSecondary, padding: 7)),
            .init(
                "Inactive selection",
                .stack([.label("Lake", .textSecondary)], fill: .fillSecondary, padding: 9)),
            .init(
                "Multiple rows selected",
                .stack([
                    .stack(
                        [.label("Lake", .selectionForeground), .label("Ridge", .selectionForeground)],
                        fill: .selectionBackground, padding: 8), .label("Summit"),
                ])),
            .init(
                "Navigation title · Subtitle",
                .stack(
                    [
                        .label("Library", font: .headline),
                        .label("12 saved routes", .textSecondary, font: .caption),
                    ], spacing: 2)),
            .init(
                "Navigation title · Menu",
                .row([.label("Library", font: .headline), .icon("chevron.down.circle.fill", .textSecondary)])),
            .init(
                "Toolbar · Overflow",
                .row(
                    [
                        .icon("square.and.pencil", .actionTint), .icon("plus", .actionTint),
                        .icon("ellipsis.circle.fill", .actionTint),
                    ], fill: .fillTertiary, padding: 9
                ).rounded(22)),
            .init(
                "Inspector",
                .stack(
                    [
                        .label("Details", font: .headline), .divider(.separatorStandard),
                        .label("Trail name", .textSecondary), .field(.label("Alpine lake")),
                    ], fill: .surfaceSecondary, padding: 10)),
        ])

    static let contentStates = Self(
        "Content and presentation states",
        [
            .init("Rounded editor · iOS", .field(.label("Day 1\nFollow the ridge.")).rounded(12)),
            .init(
                "Async image · Empty",
                .stack(
                    [.icon("photo", .textTertiary), .bar(.fillSecondary, width: 84)], fill: .fillQuaternary,
                    padding: 14)),
            .init(
                "Async image · Success",
                .stack(
                    [.label("mountain.2.fill", "Lake trail", .brandPrimary, font: .title)],
                    fill: .surfaceCard, padding: 14)),
            .init(
                "Async image · Failure",
                .stack(
                    [.label("photo", "No preview", .textDisabled), .label("Retry", .actionTint)],
                    fill: .surfaceContainer, padding: 10)),
            .init(
                "Image · Highlighted",
                .row([.icon("photo.fill", .selectionForeground)], fill: .selectionBackground, padding: 10)),
            .init("Image · Template", .icon("photo.fill", .actionTint)),
            .init(
                "Content unavailable · Error",
                .stack([
                    .label("wifi.slash", "Offline", .statusWarning, font: .heading),
                    .label("Reconnect to download.", .textSecondary), .label("Retry", .actionTint),
                ])),
            .init(
                "Sheet · Compact",
                .stack(
                    [.bar(.fillPrimary, width: 36), .label("Choose a route", font: .headline)],
                    fill: .surfaceElevated, padding: 10)),
            .init(
                "Confirmation dialog",
                .stack(
                    [
                        .label("Remove download?", font: .headline), .divider(.separatorStandard),
                        .label("Remove", .actionDestructive), .divider(.separatorStandard),
                        .label("Cancel", .actionTint),
                    ], fill: .surfaceElevated, padding: 10)),
            .init(
                "Alert · Text entry",
                .stack(
                    [
                        .label("Rename", font: .headline), .field(.label("Ridge"), .borderFocus),
                        .row([.label("Cancel", .actionTint), .label("Save", .actionTint, font: .bold)]),
                    ], fill: .surfaceCard, padding: 10)),
            .init(
                "Find and replace",
                .stack([
                    .field(.label("magnifyingglass", "Lake", .textPrimary)),
                    .field(.label("Replace", .textPlaceholder)), .label("Replace all", .actionTint),
                ])),
            .init(
                "Menu · Destructive",
                .row([.label("trash", "Delete", .actionDestructive)], fill: .surfaceElevated, padding: 9)),
            .init("Menu · Mixed", .label("minus", "Offline maps", .textPrimary)),
            .init("Menu · Keyboard shortcut", .row([.label("Save"), .label("⌘S", .textSecondary)])),
            .init(
                "Menu · Inline section",
                .stack(
                    [
                        .label("Sort by", .textSecondary, font: .caption),
                        .label("checkmark", "Name", .actionTint), .label("Date"),
                    ], fill: .surfaceElevated, padding: 10)),
        ])
}
