import ChromaCore

extension GallerySection {
    static let configurations = Self(
        "UIKit button configurations",
        ButtonConfiguration.allCases.flatMap { style in
            ButtonState.allCases.map { state in
                GallerySample("\(style.rawValue) · \(state.rawValue)", style.sample(state))
            }
        })

    enum ButtonConfiguration: String, CaseIterable {
        case plain = "Plain"
        case gray = "Gray"
        case tinted = "Tinted"
        case filled = "Filled"
        case borderless = "Borderless"
        case bordered = "Bordered"
        case borderedTinted = "Bordered tinted"
        case prominent = "Bordered prominent"
        case glass = "Glass"
        case prominentGlass = "Prominent glass"
        case clear = "Clear glass"
        case prominentClear = "Prominent clear glass"

        func sample(_ state: ButtonState) -> GalleryNode {
            let base: (ink: Token, fill: Token?, edge: Token?, glass: GalleryNode.GlassStyle?) =
                switch self {
                case .plain: (.actionTint, nil, nil, nil)
                case .gray: (.textPrimary, .fillSecondary, nil, nil)
                case .tinted: (.actionTint, .fillTertiary, nil, nil)
                case .filled: (.actionOnPrimary, .actionPrimary, nil, nil)
                case .borderless: (.textPrimary, nil, nil, nil)
                case .bordered: (.textPrimary, .surfaceSecondary, .borderStandard, nil)
                case .borderedTinted: (.actionTint, .fillTertiary, .actionTint, nil)
                case .prominent: (.actionOnPrimary, .actionPrimary, .borderStrong, nil)
                case .glass: (.textPrimary, nil, nil, .regular)
                case .prominentGlass: (.actionOnPrimary, nil, nil, .prominent)
                case .clear: (.textPrimary, nil, nil, .clear)
                case .prominentClear: (.actionOnPrimary, nil, nil, .prominentClear)
                }
            var ink = base.ink
            var fill = base.fill
            var edge = base.edge
            var title = "Save"
            var symbol: String?
            var ring: Token?
            switch state {
            case .normal: break
            case .hovered: ring = .borderSubtle
            case .pressed:
                ink = .actionOnSecondary
                fill = .actionSecondary
            case .focused: ring = .borderFocus
            case .selected:
                symbol = "checkmark"
                title = "Saved"
            case .disabled:
                ink = .textDisabled
                fill = .actionDisabled
                edge = nil
            case .loading:
                symbol = "progress.indicator"
                title = "Saving…"
            }
            let label = GalleryNode(content: .label(title, symbol: symbol, ink, .emphasis))
            var button = GalleryNode.row([label], fill: fill, border: edge, padding: 10)
            button.glass = fill == nil ? base.glass : nil
            if base.glass != nil { button.radius = 22 }
            return .row([button], border: ring, padding: 3).rounded(button.radius + 3)
        }
    }

    static let buttonDetails = Self(
        "Button types and corners",
        [
            .init("System", .label("Continue", .actionTint)),
            .init(
                "Custom",
                .row(
                    [.label("mountain.2.fill", "Trails", .brandPrimary)], border: .brandSecondary, padding: 9)
            ),
            .init(
                "Detail disclosure",
                .row([.icon("info.circle", .actionTint), .icon("chevron.right", .textTertiary)])),
            .init("Info light", .row([.icon("info.circle", .textInverse)], fill: .textPrimary, padding: 9)),
            .init("Info dark", .icon("info.circle", .textPrimary)),
            .init("Contact add", .icon("plus.circle.fill", .actionTint)),
            .init("Close", .icon("xmark.circle.fill", .textSecondary)),
            .init("Leading image", .label("arrow.left", "Back", .actionTint)),
            .init("Trailing image", .row([.label("Next", .actionTint), .icon("arrow.right", .actionTint)])),
            .init(
                "Top image",
                .stack([.icon("square.and.arrow.up", .actionTint), .label("Share", .actionTint)])),
            .init("Bottom image", .stack([.label("More", .actionTint), .icon("chevron.down", .actionTint)])),
            .init(
                "Paste · Available",
                .row(
                    [.label("doc.on.clipboard.fill", "Paste", .actionOnPrimary)], fill: .actionPrimary,
                    padding: 8)),
            .init(
                "Paste · Unavailable",
                .row([.label("doc.on.clipboard", "Paste", .textDisabled)], fill: .actionDisabled, padding: 8)),
        ]
            + [("Fixed", 0.0), ("Small", 4), ("Medium", 8), ("Large", 14), ("Capsule", 24)].map {
                name, radius in
                GallerySample(
                    name,
                    .row([.label("Continue", .actionOnPrimary)], fill: .actionPrimary, padding: 10).rounded(
                        radius))
            })

    static let barItems = Self(
        "System bar buttons",
        [
            .init(
                "Done and cancel",
                .row([.label("Cancel", .actionTint), .label("Done", .actionTint, font: .bold)])),
            .init(
                "Edit and save",
                .row([.label("Edit", .actionTint), .label("Save", .actionTint, font: .bold)])),
        ]
            + [
                ("Add", "plus"), ("Compose", "square.and.pencil"), ("Reply", "arrowshape.turn.up.left"),
                ("Action", "square.and.arrow.up"), ("Organize", "folder"), ("Bookmarks", "book"),
                ("Search", "magnifyingglass"),
                ("Refresh", "arrow.clockwise"), ("Stop", "stop.fill"), ("Camera", "camera"),
                ("Trash", "trash"), ("Play", "play.fill"),
                ("Pause", "pause.fill"), ("Rewind", "backward.fill"), ("Fast forward", "forward.fill"),
                ("Undo", "arrow.uturn.backward"),
                ("Redo", "arrow.uturn.forward"), ("Close", "xmark"), ("Writing tools", "textformat"),
                ("Page curl", "doc"),
            ].map { title, symbol in
                GallerySample(
                    title,
                    .row(
                        [
                            .icon(symbol, .actionTint),
                            .row([.icon(symbol, .actionTint)], fill: .fillSecondary, padding: 6),
                            .icon(symbol, .textDisabled),
                        ], spacing: 18))
            })

    static let tabItems = Self(
        "System tab items",
        [
            ("Bookmarks", "book"), ("Contacts", "person.crop.circle"), ("Downloads", "arrow.down.circle"),
            ("Favorites", "star"), ("Featured", "sparkles"), ("History", "clock"),
            ("More", "ellipsis.circle"),
            ("Most recent", "calendar"), ("Most viewed", "eye"), ("Recents", "clock.arrow.circlepath"),
            ("Search", "magnifyingglass"), ("Top rated", "hand.thumbsup"),
        ].map { title, symbol in
            GallerySample(
                title,
                .row([
                    .label(symbol, title, .textSecondary, font: .caption),
                    .row(
                        [.label(symbol, title, .actionTint, font: .caption)], fill: .fillTertiary, padding: 7
                    ).rounded(16),
                ]))
        })
}
