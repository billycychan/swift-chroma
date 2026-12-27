import ChromaCore
import SwiftUI

struct GalleryCanvas: View {
    let model: StudioModel

    var body: some View {
        GeometryReader { space in
            let width = min(700, max(314, space.size.width - 32))
            let compareWidth = min(620, max(314, (space.size.width - 48) / 2))
            ScrollViewReader { proxy in
                ScrollView([.horizontal, .vertical]) {
                    HStack(alignment: .top, spacing: 16) {
                        if model.comparing {
                            scene(dark: false, width: compareWidth)
                            scene(dark: true, width: compareWidth)
                        } else {
                            scene(dark: model.darkPreview, width: width)
                        }
                    }
                    .padding(16)
                    .frame(minWidth: space.size.width)
                }
                .id(model.gallery.scenario)
                .scrollBounceBehavior(.basedOnSize)
                .task(id: model.gallery.reveal) {
                    guard let reveal = model.gallery.reveal else { return }
                    await Task.yield()
                    guard !Task.isCancelled, model.gallery.reveal == reveal else { return }
                    proxy.scrollTo(GalleryAnchor(path: reveal.path, appearance: reveal.appearance))
                }
            }
        }
    }

    func scene(dark: Bool, width: CGFloat) -> some View {
        let mode: Appearance =
            dark
            ? (model.increasedContrast ? .darkHigh : .dark) : (model.increasedContrast ? .lightHigh : .light)
        return VStack(alignment: .leading, spacing: 7) {
            if model.comparing {
                Text(mode.title).font(.caption.weight(.medium)).foregroundStyle(.secondary)
            }
            GalleryElement(model: model, node: model.gallery.scenario.scene, appearance: mode, path: [])
                .clipShape(.rect(cornerRadius: 12))
                // Shadow the canvas once so individual controls don't tint other semantic colors.
                .compositingGroup()
                .shadow(color: .black.opacity(0.16), radius: 10, y: 5)
                .environment(\.colorScheme, dark ? .dark : .light)
                .accessibilityElement(children: .contain)
                .accessibilityLabel("\(model.gallery.scenario.rawValue) · \(mode.title)")
        }
        .frame(width: width)
    }
}

private struct GalleryAnchor: Hashable {
    let path: [Int]
    let appearance: Appearance
}

private struct GalleryElement: View {
    let model: StudioModel
    let node: GalleryNode
    let appearance: Appearance
    let path: [Int]

    private let radius: CGFloat = 8

    var body: some View {
        content
            .padding(node.padding)
            .background {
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
            .id(GalleryAnchor(path: path, appearance: appearance))
    }

    @ViewBuilder private var content: some View {
        switch node.content {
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
                    Text(text).fixedSize(horizontal: false, vertical: true)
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

    private func elements(_ children: [GalleryNode]) -> some View {
        ForEach(children.indices, id: \.self) { index in
            GalleryElement(model: model, node: children[index], appearance: appearance, path: path + [index])
        }
    }

    private func color(_ token: Token) -> Color {
        SummitPaint(model.system, token, appearance, desktop: true).color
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
    fileprivate var font: Font {
        switch self {
        case .body: .body
        case .caption: .caption
        case .emphasis: .callout.weight(.semibold)
        case .heading: .title3.weight(.semibold)
        case .title: .title2.bold()
        }
    }
}
