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
            case .color(let rgb): keys += " \(rgb.hex)"
            }
            let haystack = keys.lowercased()
            return words.allSatisfy { haystack.contains($0) }
        }
    }
}

struct TokenBrowser: View {
    @Bindable var model: StudioModel
    let searchRequest: Int
    var didSelect: () -> Void = {}
    @State private var search = ""
    @State private var pendingReveal: Token?
    @FocusState private var finding: Bool

    var body: some View {
        let matches = model.system.matching(search, in: model.appearance)
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Colors").font(.title2.bold())
                Spacer()
                Text("\(matches.count)").font(.callout.monospacedDigit()).foregroundStyle(.secondary)
            }.padding(.horizontal, 16).padding(.top, 16)
            HStack(spacing: 5) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Find role, use or hex", text: $search)
                    .textFieldStyle(.plain).focused($finding)
                    .onSubmit {
                        if let token = matches.first { select(token) }
                    }
                if !search.isEmpty {
                    Button("Clear", systemImage: "xmark.circle.fill") { search = "" }
                        .buttonStyle(.plain).labelStyle(.iconOnly)
                }
            }.padding(7).background(.quaternary, in: .rect(cornerRadius: 9)).padding(12)
            ScrollViewReader { proxy in
                List(
                    selection: Binding<Token?>(
                        get: { model.canvasToken },
                        set: { token in
                            if let token { select(token) }
                        })
                ) {
                    ForEach(groups, id: \.self) { group in
                        let tokens = matches.filter { $0.group == group }
                        if !tokens.isEmpty {
                            Section(group.capitalized) {
                                ForEach(tokens, id: \.self) { token in
                                    row(token).tag(token).id(token)
                                }
                            }
                        }
                    }
                }.listStyle(.sidebar).scrollContentBackground(.hidden)
                    .onChange(of: model.tokenRevealRequest, initial: true) {
                        let token = model.canvasToken
                        if matches.contains(token) {
                            pendingReveal = nil
                            proxy.scrollTo(token)
                        } else {
                            pendingReveal = token
                            search = ""
                        }
                    }
                    .onChange(of: matches) {
                        guard let token = pendingReveal, matches.contains(token) else { return }
                        pendingReveal = nil
                        proxy.scrollTo(token)
                    }
                    .overlay {
                        if matches.isEmpty {
                            ContentUnavailableView("No colors", systemImage: "magnifyingglass")
                        }
                    }
            }
        }.onChange(of: searchRequest) { finding = true }
            .onAppear { if searchRequest > 0 { finding = true } }
    }

    private var groups: [String] {
        var seen: Set<String> = []
        return Token.allCases.map(\.group).filter { seen.insert($0).inserted }
    }

    private func select(_ token: Token) {
        pendingReveal = nil
        model.inspectCanvas(token, in: model.appearance, revealInBrowser: false)
        finding = false
        didSelect()
    }

    private func row(_ token: Token) -> some View {
        let mode = model.appearance
        return HStack {
            RoundedRectangle(cornerRadius: 5).fill(
                SummitPaint(model.system, token, mode, desktop: model.canvasPaintsMac).swatch
            )
            .stroke(.primary.opacity(0.14)).frame(width: 17, height: 17)
            Text(token.title).lineLimit(1).minimumScaleFactor(0.83)
            Spacer(minLength: 0)
            if model.system.isOverridden(token, mode) {
                Image(systemName: "pin.fill").accessibilityLabel("Pinned")
            } else if model.system[token, mode] == .system {
                Image(systemName: "apple.logo").accessibilityLabel("System")
            }
        }.help("Theme.\(token.rawValue)")
    }
}
