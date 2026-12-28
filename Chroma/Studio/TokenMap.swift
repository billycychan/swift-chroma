import ChromaCore
import SwiftUI

struct TokenMap: View {
    let model: StudioModel
    let find: () -> Void
    let didSelect: () -> Void
    @FocusState private var focused: Token?

    static let groups = Token.allCases.reduce(into: [[Token]]()) { rows, token in
        if rows.last?.first?.group != token.group { rows.append([]) }
        rows[rows.count - 1].append(token)
    }

    var body: some View {
        let visible = model.canvasVisibleTokens
        VStack(spacing: 0) {
            HStack(spacing: 7) {
                Text("Roles").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                Text("\(Token.allCases.count)").foregroundStyle(.secondary).monospacedDigit()
                Spacer()
                Circle().frame(width: 5, height: 5).accessibilityHidden(true)
                Text(model.canvas == .gallery ? "\(visible.count) in gallery" : "\(visible.count) in view")
                    .font(.callout.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 10)
            .help(
                model.canvas == .gallery
                    ? "A dot marks each color used in the Gallery."
                    : "A dot marks each color used in the current Summit scene.")
            Button(action: find) {
                HStack {
                    Image(systemName: "magnifyingglass")
                    Text("Find role, use or hex")
                    Spacer()
                    Text("⌘F")
                }
                .foregroundStyle(.secondary).padding(8)
                .background(.quaternary, in: .rect(cornerRadius: 9)).contentShape(.rect)
            }
            .buttonStyle(.plain).accessibilityLabel("Find a color").padding(.bottom, 6)
            GeometryReader { proxy in
                let width = floor((proxy.size.width - 80) / 7)
                let height = max(38, proxy.size.height / CGFloat(Self.groups.count))
                let size = min(width - 6, height - 11)
                ScrollViewReader { scroll in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(Self.groups, id: \.self) { row in
                                HStack(spacing: 0) {
                                    Text(row.first?.group.capitalized ?? "")
                                        .font(.callout.weight(.medium))
                                        .lineLimit(1).minimumScaleFactor(0.85)
                                        .frame(width: 80, alignment: .leading)
                                    ForEach(row, id: \.self) { token in
                                        swatch(token, visible: visible.contains(token), size: max(12, size))
                                            .frame(width: width).id(token)
                                    }
                                }
                                .frame(height: height)
                            }
                        }
                    }.scrollBounceBehavior(.basedOnSize)
                        .onChange(of: model.canvasToken, initial: true) {
                            scroll.scrollTo(model.canvasToken)
                        }
                        .onChange(of: focused) {
                            if let focused { scroll.scrollTo(focused) }
                        }
                }
            }
            Divider()
            readout
        }
        .padding(.horizontal, 13)
        .defaultFocus($focused, model.canvasToken)
        .onChange(of: focused) {
            if model.canvas == .gallery {
                model.gallery.focused = focused
            } else {
                model.hoveredToken = focused == model.inspectedToken ? nil : focused
            }
        }
        .onChange(of: model.tokenRevealRequest) {
            model.canvasHoveredToken = nil
            focused = nil
        }
        .onChange(of: model.canvas) { focused = nil }
        .onDisappear {
            model.canvasHoveredToken = nil
            model.gallery.focused = nil
        }
    }

    private var readout: some View {
        let token =
            (model.canvas == .gallery ? model.gallery.activeToken : model.hoveredToken) ?? model.canvasToken
        let paint = SummitPaint(model.system, token, model.appearance, desktop: model.canvasPaintsMac)
        return HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 7).fill(paint.swatch).stroke(.primary.opacity(0.14))
                .frame(width: 28, height: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(token.group.capitalized) · \(token.title)").font(.headline)
                let system = model.system[token, model.appearance] == .system
                Text(system ? "\(paint.value) · System sample" : paint.value)
                    .font(.caption.monospaced()).foregroundStyle(.secondary)
            }.lineLimit(1).minimumScaleFactor(0.85)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 11)
    }

    private func swatch(_ token: Token, visible: Bool, size: CGFloat) -> some View {
        let selected = model.canvasToken == token
        let hovering = model.canvasHoveredToken == token
        let pinned = model.system.isOverridden(token, model.appearance)
        let paint = SummitPaint(model.system, token, model.appearance, desktop: model.canvasPaintsMac)
        let label = "\(token.group.capitalized) · \(token.title)"
        let usage = token == .brandPrimary ? "Primary action and tint source" : token.componentUsage
        let detail =
            visible
            ? (model.canvas == .gallery ? "In gallery" : "In view")
            : model.canvas == .gallery
                ? "No gallery sample" : token.macOnly ? "Mac" : usage ?? "Theme only"
        return Button {
            model.inspectCanvas(token, in: model.appearance, revealInBrowser: false)
            didSelect()
        } label: {
            VStack(spacing: 4) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(paint.swatch).strokeBorder(.primary.opacity(0.16))
                    .frame(width: size, height: size)
                    .overlay {
                        if selected || hovering {
                            RoundedRectangle(cornerRadius: 8)
                                .strokeBorder(hovering ? Color.accentColor : .primary, lineWidth: 2)
                                .padding(-3)
                        }
                    }
                    .overlay(alignment: .topTrailing) {
                        if pinned {
                            Image(systemName: "pin.fill").font(.caption2).foregroundStyle(paint.ink)
                                .padding(1)
                        }
                    }
                Circle().frame(width: 4, height: 4).opacity(visible ? 1 : 0)
            }
            .frame(maxWidth: .infinity, minHeight: 34).contentShape(.rect)
        }
        .buttonStyle(.plain)
        .focusable(interactions: .activate)
        .focused($focused, equals: token)
        .onMoveCommand { direction in
            guard let row = Self.groups.firstIndex(where: { $0.contains(token) }),
                let column = Self.groups[row].firstIndex(of: token)
            else { return }
            let nextRow = row + (direction == .up ? -1 : direction == .down ? 1 : 0)
            let nextColumn = column + (direction == .left ? -1 : direction == .right ? 1 : 0)
            guard Self.groups.indices.contains(nextRow), nextColumn >= 0 else { return }
            let group = Self.groups[nextRow]
            focused = group[min(nextColumn, group.count - 1)]
        }
        .onHover { inside in
            if inside {
                model.canvasHoveredToken = token
            } else if model.canvasHoveredToken == token {
                model.canvasHoveredToken = nil
            }
        }
        .accessibilityLabel(label)
        .accessibilityHint("Inspect this role in \(model.appearance.title)")
        .accessibilityValue("\(paint.value), \(detail)\(pinned ? ", pinned" : "")")
        .accessibilityAddTraits(selected ? .isSelected : [])
        .help("\(label) · \(paint.value)\n\(detail)")
    }
}
