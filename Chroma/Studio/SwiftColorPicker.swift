import ChromaCore
import SwiftUI

struct SwiftColorPicker: View {
    let system: DesignSystem
    let appearance: Appearance
    @Binding var selection: SwiftSelection
    @State private var query = ""
    @State private var palette: Bool

    init(system: DesignSystem, appearance: Appearance, selection: Binding<SwiftSelection>) {
        self.system = system
        self.appearance = appearance
        _selection = selection
        _palette = State(initialValue: selection.wrappedValue.colors.isSubset(of: SwiftColor.swatches))
    }

    private var visible: [SwiftColor] {
        if palette {
            return SwiftColor.swatches.filter { item in
                query.isEmpty || item.title.localizedStandardContains(query)
                    || sample(item).hex.localizedStandardContains(query)
            }
        }
        return system.matching(query, in: appearance).map(SwiftColor.role)
    }

    var body: some View {
        VStack(spacing: 10) {
            Picker("Color source", selection: $palette) {
                Text("Roles").tag(false)
                Text("Palette").tag(true)
            }
            .labelsHidden().pickerStyle(.segmented)
            .onChange(of: palette) { query = "" }
            TextField(palette ? "Find a swatch" : "Find a role", text: $query)
                .textFieldStyle(.roundedBorder)
                .overlay(alignment: .trailing) {
                    if !query.isEmpty {
                        Button("Clear Search", systemImage: "xmark.circle.fill") { query = "" }
                            .labelStyle(.iconOnly).buttonStyle(.plain).foregroundStyle(.secondary)
                            .padding(.trailing, 6)
                    }
                }
            let items = visible
            ScrollViewReader { reader in
                List {
                    if palette {
                        Section("Fixed sRGB") {
                            ForEach(items, id: \.self) { row($0) }
                        }
                    } else {
                        let groups = Set(Token.allCases.map(\.group)).sorted()
                        ForEach(groups, id: \.self) { group in
                            let roles = items.filter { item in
                                if case .role(let token) = item { return token.group == group }
                                return false
                            }
                            if !roles.isEmpty {
                                Section(group.capitalized) {
                                    ForEach(roles, id: \.self) { row($0) }
                                }
                            }
                        }
                    }
                }
                .listStyle(.sidebar)
                .scrollContentBackground(.hidden)
                .overlay {
                    if items.isEmpty { ContentUnavailableView.search(text: query) }
                }
                .onAppear {
                    if let first = selection.ordered.first, case .role(let role) = first,
                        role.group != "action"
                    {
                        reader.scrollTo(first, anchor: .center)
                    }
                }
            }
            Divider()
            HStack {
                Button(query.isEmpty ? (palette ? "All Swatches" : "All Roles") : "Select Matches") {
                    for item in items { selection.select(item) }
                }.disabled(items.isEmpty)
                Spacer()
                Button("Clear All") { selection.colors.removeAll() }.disabled(selection.colors.isEmpty)
            }.controlSize(.small)
        }
        .padding(14)
        .frame(width: 248)
        .background(.bar)
    }

    private func sample(_ item: SwiftColor) -> RGB {
        switch item {
        case .swatch(let family): system.foundations[family]
        case .role(let token): system.preview(token, appearance)
        }
    }

    private func row(_ item: SwiftColor) -> some View {
        Toggle(
            isOn: Binding(
                get: { selection.colors.contains(item) },
                set: { checked in
                    if checked { selection.select(item) } else { selection.colors.remove(item) }
                })
        ) {
            HStack {
                ColorChip(color: sample(item))
                if case .role(let token) = item {
                    Text(token.title)
                } else {
                    Text(item.title)
                }
                Spacer(minLength: 0)
            }.contentShape(.rect)
        }
        .toggleStyle(.checkbox)
        .accessibilityLabel(item.title)
        .help(item.companion.map { "Also selects \($0.title). You can remove it separately." } ?? item.title)
    }
}

struct ColorChip: View {
    let color: RGB

    var body: some View {
        RoundedRectangle(cornerRadius: 4).fill(color.display)
            .overlay { RoundedRectangle(cornerRadius: 4).strokeBorder(.primary.opacity(0.14)) }
            .frame(width: 17, height: 17)
            .accessibilityHidden(true)
    }
}
