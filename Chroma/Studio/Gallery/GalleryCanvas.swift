import ChromaCore
import SwiftUI

struct GalleryCanvas: View {
    @AppStorage("gallery.spacing") private var spacing = GallerySpacing.standard
    let model: StudioModel

    // Scrolling updates the bookmark, but only a column change needs to read it.
    private final class Bookmark { var row: GalleryRow.ID? }
    @State private var bookmark = Bookmark()

    var body: some View {
        GeometryReader { space in
            let width =
                model.comparing ? max(314, (space.size.width - 48) / 2) : max(314, space.size.width - 32)
            let columns = spacing.columns(in: width)
            let rows = GalleryRow.rows(columns: columns)
            let colors = GalleryColors(system: model.system)
            ScrollViewReader { proxy in
                ScrollView([.vertical, .horizontal]) {
                    LazyVStack(alignment: .leading, spacing: 14) {
                        Text("Custom previews · UIKit simulated · Select a color to inspect it")
                            .font(.callout).foregroundStyle(.secondary)
                        ForEach(rows) { row in
                            VStack(alignment: .leading, spacing: 8) {
                                if row.start == 0 {
                                    Text(row.section.title).font(.title2.bold()).accessibilityAddTraits(
                                        .isHeader
                                    ).padding(.top, 10)
                                    if row.section.title == GallerySection.native.title
                                        || row.section.title == GallerySection.references.title
                                    {
                                        Text(
                                            "System controls use your tint where supported. Select a sample to inspect the tint."
                                        )
                                        .font(.callout).foregroundStyle(.secondary).frame(
                                            maxWidth: width, alignment: .leading)
                                    }
                                }
                                HStack(alignment: .top, spacing: 16) {
                                    if model.comparing {
                                        pane(row, width, colors, false)
                                        pane(row, width, colors, true)
                                    } else {
                                        pane(row, width, colors, model.darkPreview)
                                    }
                                }
                            }
                            .id(row.id)
                            .onGeometryChange(for: Bool.self) { geometry in
                                let frame = geometry.frame(in: .scrollView)
                                return frame.minY <= 16 && frame.maxY > 2
                            } action: { atTop in
                                if atTop { bookmark.row = row.id }
                            }
                        }
                    }.padding(16)
                }
                .task(id: columns) { [topRow = bookmark.row] in
                    guard let topRow,
                        let row = rows.first(where: {
                            $0.section.title == topRow.section && $0.samples.indices.contains(topRow.start)
                        })
                    else { return }
                    await Task.yield()
                    guard !Task.isCancelled else { return }
                    proxy.scrollTo(row.id, anchor: .topLeading)
                }
                .scrollBounceBehavior(.basedOnSize)
                .task(id: model.gallery.reveal) {
                    guard let reveal = model.gallery.reveal,
                        let row = rows.first(where: {
                            $0.section.title == reveal.section && $0.samples.indices.contains(reveal.index)
                        })
                    else { return }
                    await Task.yield()
                    guard !Task.isCancelled else { return }
                    proxy.scrollTo(row.id, anchor: .topLeading)
                }
            }
        }
    }

    private func pane(_ row: GalleryRow, _ width: CGFloat, _ colors: GalleryColors, _ dark: Bool) -> some View
    {
        let mode: Appearance =
            dark
            ? (model.increasedContrast ? .darkHigh : .dark) : (model.increasedContrast ? .lightHigh : .light)
        return HStack(alignment: .top, spacing: 12) {
            ForEach(row.samples.indices, id: \.self) { index in
                let sample = row.samples[index]
                VStack(alignment: .leading, spacing: 6) {
                    Text(model.comparing ? "\(sample.title) · \(mode.title)" : sample.title)
                        .font(.callout.weight(.medium)).foregroundStyle(.secondary)
                    specimen(sample, appearance: mode, colors: colors)
                }.frame(width: (width + 12) / CGFloat(row.columns) - 12, alignment: .leading)
            }
        }.frame(width: width, alignment: .leading)
    }

    func specimen(_ sample: GallerySample, appearance: Appearance, colors: GalleryColors) -> some View {
        GalleryElement(
            model: model, node: .stack([sample.node], fill: .backgroundPrimary, padding: 14),
            appearance: appearance, colors: colors
        )
        .environment(\.colorScheme, appearance.isDark ? .dark : .light)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(sample.title) · \(appearance.title)")
    }
}

private struct GalleryRow: Identifiable {
    let section: GallerySection
    let start: Int
    let columns: Int
    struct ID: Hashable {
        let section: String
        let start: Int
    }
    var id: ID { ID(section: section.title, start: start) }
    var samples: ArraySlice<GallerySample> { section.samples[start...].prefix(columns) }

    static func rows(columns: Int) -> [Self] {
        GallerySection.catalog.flatMap { section in
            let count = section.title == GallerySection.contexts.title ? 1 : columns
            return stride(from: 0, to: section.samples.count, by: count).map {
                Self(section: section, start: $0, columns: count)
            }
        }
    }
}

@MainActor
final class GalleryColors {
    private let system: DesignSystem
    private var cache: [Appearance: [Token: Color]] = [:]

    init(system: DesignSystem) { self.system = system }

    func resolve(_ token: Token, in appearance: Appearance) -> Color {
        if let color = cache[appearance]?[token] { return color }
        let color = SummitPaint(system, token, appearance, desktop: true).color
        cache[appearance, default: [:]][token] = color
        return color
    }
}

private struct GalleryElement: View {
    let model: StudioModel
    let node: GalleryNode
    let appearance: Appearance
    let colors: GalleryColors

    private var radius: CGFloat { node.radius }

    var body: some View {
        content
            .padding(node.padding)
            .background {
                if let glass = node.glass {
                    let material: Glass = glass == .clear || glass == .prominentClear ? .clear : .regular
                    if glass.tinted {
                        inspect(.actionPrimary) {
                            Color.clear.glassEffect(material.tint(color(.actionPrimary)), in: .capsule)
                                .contentShape(.capsule)
                        }.overlay { outline(.actionPrimary) }
                    } else {
                        Color.clear.glassEffect(material, in: .capsule).allowsHitTesting(false)
                    }
                }
                if let fill = node.fill {
                    inspect(fill) {
                        RoundedRectangle(cornerRadius: radius)
                            .fill(color(fill))
                            .contentShape(.interaction, .rect(cornerRadius: radius))
                    }
                    .overlay { outline(fill) }
                }
            }
            .overlay {
                if let border = node.border {
                    let ring = GalleryEdge(radius: radius)
                    inspect(border) {
                        RoundedRectangle(cornerRadius: radius)
                            .strokeBorder(color(border), lineWidth: border == .borderFocus ? 2 : 1)
                            .contentShape(.interaction, ring, eoFill: true)
                    }
                    .overlay { outline(border) }
                }
            }

    }

    @ViewBuilder private var content: some View {
        switch node.content {
        case .native(let control):
            reference(control.preview(tint: color(.actionTint)))
        case .reference(let referenceStyle):
            reference(referenceStyle.preview(tint: color(.actionTint)))
        case .stack(let children, let horizontal, let spacing):
            if horizontal {
                HStack(alignment: .firstTextBaseline, spacing: spacing) { elements(children) }
            } else {
                VStack(alignment: .leading, spacing: spacing) { elements(children) }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        case .label(let text, let symbol, let token, let style):
            inspect(token) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    if let symbol { Image(systemName: symbol).accessibilityHidden(true) }
                    if !text.isEmpty {
                        style.decorate(Text(text))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .font(style.font)
                .foregroundStyle(color(token))
                .contentShape(.rect)
            }
            .overlay { outline(token) }
        case .divider(let token):
            inspect(token) {
                color(token).frame(height: 1).padding(.vertical, 4).contentShape(.rect)
            }
            .overlay { outline(token) }
        case .bar(let token, let width):
            inspect(token) {
                Capsule().fill(color(token)).frame(width: width, height: 8)
            }
            .overlay { outline(token) }
        }
    }

    private func reference(_ preview: some View) -> some View {
        inspect(.actionTint) {
            preview.focusable(false)
                .tint(color(.actionTint))
                .allowsHitTesting(false)
                .accessibilityHidden(true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
        }.overlay { outline(.actionTint) }
    }

    private func elements(_ children: [GalleryNode]) -> some View {
        ForEach(children.indices, id: \.self) { index in
            GalleryElement(model: model, node: children[index], appearance: appearance, colors: colors)
        }
    }

    private func color(_ token: Token) -> Color {
        colors.resolve(token, in: appearance)
    }

    private func inspect<Content: View>(_ token: Token, @ViewBuilder content: () -> Content) -> some View {
        Button {
            model.inspectCanvas(token, in: appearance)
        } label: {
            content()
        }
        .buttonStyle(.plain)
        .accessibilityHint("Inspect \(token.rawValue) in \(appearance.title)")
        .accessibilityLabel(accessibilityLabel(token))
        .help("Inspect \(token.rawValue) · \(appearance.title)")
    }

    private func accessibilityLabel(_ token: Token) -> String {
        if case .label(let text, _, _, _) = node.content { return "\(text) · \(token.rawValue)" }
        return token.rawValue
    }

    @ViewBuilder private func outline(_ token: Token) -> some View {
        if model.gallery.activeToken == token {
            RoundedRectangle(cornerRadius: radius)
                .strokeBorder(.white, lineWidth: 4)
                .overlay { RoundedRectangle(cornerRadius: radius).strokeBorder(.indigo, lineWidth: 2) }
                .padding(-2)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

private struct GalleryEdge: Shape {
    let radius: CGFloat

    func path(in rect: CGRect) -> Path {
        let outer = RoundedRectangle(cornerRadius: radius).path(in: rect)
        guard rect.width > 12, rect.height > 12 else { return outer }
        var edge = outer
        edge.addPath(RoundedRectangle(cornerRadius: 2).path(in: rect.insetBy(dx: 6, dy: 6)))
        return edge
    }
}

extension GalleryNode.FontStyle {
    fileprivate func decorate(_ text: Text) -> Text {
        switch self {
        case .underline: text.underline()
        case .dotted: text.underline(pattern: .dot)
        case .dashed: text.underline(pattern: .dash)
        case .dashDot: text.underline(pattern: .dashDot)
        case .dashDotDot: text.underline(pattern: .dashDotDot)
        case .strike: text.strikethrough()
        case .strikeDot: text.strikethrough(pattern: .dot)
        case .strikeDash: text.strikethrough(pattern: .dash)
        case .strikeDashDot: text.strikethrough(pattern: .dashDot)
        case .strikeDashDotDot: text.strikethrough(pattern: .dashDotDot)
        default: text
        }
    }

    fileprivate var font: Font {
        switch self {
        case .body, .underline, .strike, .dotted, .dashed, .dashDot, .dashDotDot, .strikeDot, .strikeDash,
            .strikeDashDot, .strikeDashDotDot:
            .body
        case .ultraLight: .body.weight(.ultraLight)
        case .thin: .body.weight(.thin)
        case .light: .body.weight(.light)
        case .medium: .body.weight(.medium)
        case .semibold: .body.weight(.semibold)
        case .heavy: .body.weight(.heavy)
        case .black: .body.weight(.black)
        case .rounded: .system(.body, design: .rounded)
        case .serif: .system(.body, design: .serif)
        case .compressed: .body.width(.compressed)
        case .condensed: .body.width(.condensed)
        case .expanded: .body.width(.expanded)
        case .digits: .body.monospacedDigit()
        case .italic: .body.italic()
        case .bold: .body.bold()
        case .code: .body.monospaced()
        case .largeTitle: .largeTitle
        case .title1: .title
        case .headline: .headline
        case .subheadline: .subheadline
        case .callout: .callout
        case .footnote: .footnote
        case .caption2: .caption2
        case .caption: .caption
        case .emphasis: .callout.weight(.semibold)
        case .heading: .title3.weight(.semibold)
        case .title: .title2.bold()
        }
    }
}
