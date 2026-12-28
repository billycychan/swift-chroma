import ChromaCore
import SwiftUI

extension DesignSystem {
    func matching(_ query: String, in mode: Appearance) -> [Token] {
        let words = query.lowercased().split(whereSeparator: \.isWhitespace)
        guard !words.isEmpty else { return Token.allCases }
        return Token.allCases.filter { token in
            var keys = "Theme.\(token.rawValue) \(token.title)"
            if let usage = token.componentUsage {
                keys += " " + usage
                for screen in SummitScreen.allCases where screen.tokens(desktop: true).contains(token) {
                    keys +=
                        " " + screen.rawValue + " "
                        + token.usage(on: screen, desktop: false, session: SummitSession())
                }
            }
            if token.group == "action" { keys += " button" }
            if token.group == "text" { keys += " label" }
            if isOverridden(token, mode) { keys += " pinned" }
            switch self[token, mode] {
            case .system:
                keys += " system \(token.platformNames?.uiKit ?? "") \(token.appKitName ?? "")"
            case .color(let rgb):
                keys += " \(rgb.hex)"
                if !isOverridden(token, mode) { keys += " generated" }
            }
            let haystack = keys.lowercased()
            return words.allSatisfy { haystack.contains($0) }
        }
    }
}

struct RoleSearch {
    var query = "" {
        didSet { if query != oldValue { cursor = nil } }
    }
    private var cursor: Token?

    func selection(in matches: [Token]) -> Token? {
        if let cursor, matches.contains(cursor) { return cursor }
        return matches.first
    }

    mutating func move(by offset: Int, in matches: [Token]) {
        guard let current = selection(in: matches), let index = matches.firstIndex(of: current) else {
            return
        }
        cursor = matches[min(matches.count - 1, max(0, index + offset))]
    }
}

struct TokenBrowser: View {
    let model: StudioModel
    let searchRequest: Int
    let close: () -> Void
    @State private var search = RoleSearch()
    @FocusState private var finding: Bool

    private var results: [Token] { model.system.matching(search.query, in: model.appearance) }

    var body: some View {
        let matches = results
        let current = search.selection(in: matches)
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Button("Colors", systemImage: "chevron.left", action: close)
                    .buttonStyle(.borderless).help("Return to the color map (Esc)")
                Spacer()
                Text("\(model.appearance.title) · \(matches.count) roles")
                    .font(.callout.monospacedDigit()).foregroundStyle(.secondary)
            }
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Find role, use or hex", text: $search.query)
                    .textFieldStyle(.plain).focused($finding)
                    .onSubmit {
                        if let token = search.selection(in: results) { select(token) }
                    }
                    .onKeyPress(keys: [.upArrow, .downArrow]) { key in
                        let matches = results
                        search.move(by: key.key == .upArrow ? -1 : 1, in: matches)
                        guard let token = search.selection(in: matches) else { return .ignored }
                        AccessibilityNotification.Announcement("\(token.group), \(token.title)").post()
                        return .handled
                    }
                if !search.query.isEmpty {
                    Button("Clear search", systemImage: "xmark.circle.fill") {
                        search.query = ""
                        finding = true
                    }.buttonStyle(.plain).labelStyle(.iconOnly)
                }
            }.padding(8).background(.quaternary, in: .rect(cornerRadius: 9))
            if matches.isEmpty {
                ContentUnavailableView {
                    Label("No matching roles", systemImage: "magnifyingglass")
                } description: {
                    Text("Try a Swift path, “Start hike”, “pinned” or a hex in \(model.appearance.title).")
                }
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 2) {
                            ForEach(matches, id: \.self) { token in
                                row(token, selected: token == current).id(token)
                            }
                        }
                    }
                    .onChange(of: current, initial: true) {
                        if let current { proxy.scrollTo(current) }
                    }
                }
            }
        }
        .padding(13)
        .onChange(of: searchRequest, initial: true) { finding = true }
        .onExitCommand(perform: close)
    }

    private func select(_ token: Token) {
        model.inspectCanvas(token, in: model.appearance)
    }

    private func row(_ token: Token, selected: Bool) -> some View {
        let mode = model.appearance
        let paint = SummitPaint(model.system, token, mode, desktop: model.canvasPaintsMac)
        let value = model.system[token, mode] == .system ? "System" : paint.value
        return Button {
            select(token)
        } label: {
            HStack(spacing: 9) {
                RoundedRectangle(cornerRadius: 6).fill(paint.swatch)
                    .stroke(.primary.opacity(0.18)).frame(width: 26, height: 26)
                VStack(alignment: .leading, spacing: 2) {
                    Text(token.title).fontWeight(.medium)
                    Text("\(token.group.capitalized) · \(value)").font(.callout).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                if model.system.isOverridden(token, mode) {
                    Image(systemName: "pin.fill").accessibilityLabel("Pinned")
                }
                if selected { Image(systemName: "return").accessibilityHidden(true) }
            }
            .padding(7)
            .background(selected ? Color.accentColor.opacity(0.14) : .clear, in: .rect(cornerRadius: 9))
            .contentShape(.rect)
        }
        .buttonStyle(.plain).help("Theme.\(token.rawValue)")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
