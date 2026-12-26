import SwiftUI

struct LibrarySheet: View {
    let library: PaletteLibrary
    let model: StudioModel
    @Environment(\.dismiss) private var dismiss
    @State private var search = ""
    @State private var favorites = false
    @State private var editing: SavedPalette?
    @State private var deleting: SavedPalette?
    @State private var errorMessage: String?

    private var results: [SavedPalette] {
        library.items.filter {
            (!favorites || $0.favorite)
                && (search.isEmpty || $0.name.localizedStandardContains(search)
                    || $0.collection.localizedStandardContains(search)
                    || $0.palette?.colors.contains(where: { $0.hex.localizedStandardContains(search) })
                        == true)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Library").font(.largeTitle.bold())
                Spacer()
                Button("Done") { dismiss() }.keyboardShortcut(.cancelAction)
            }
            HStack {
                TextField("Find a name, collection or hex", text: $search).textFieldStyle(.roundedBorder)
                Toggle("Favorites", systemImage: "star.fill", isOn: $favorites).toggleStyle(.button)
            }
            if let message = library.loadError ?? errorMessage {
                Text(message).foregroundStyle(.red).textSelection(.enabled)
                Button("Reload") {
                    errorMessage = nil
                    library.read()
                }
            }
            if library.items.isEmpty {
                ContentUnavailableView(
                    "No saved palettes", systemImage: "swatchpalette",
                    description: Text("Press ⌘S in the studio to save your first palette."))
            } else if results.isEmpty {
                ContentUnavailableView(
                    "No matches", systemImage: "magnifyingglass",
                    description: Text("Try a different search or show all palettes."))
            } else {
                let groups = Dictionary(grouping: results, by: \.collection)
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        ForEach(groups.keys.sorted(), id: \.self) { group in
                            Text(group.isEmpty ? "Unfiled" : group).font(.headline).foregroundStyle(
                                .secondary)
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 18)], spacing: 20)
                            {
                                ForEach(groups[group] ?? []) { item in
                                    card(item)
                                }
                            }
                            Divider()
                        }
                    }.padding(4)
                }
            }
        }
        .padding(24).frame(width: 620, height: 510)
        .sheet(item: $editing) { item in SavePaletteSheet(library: library, entry: item) }
        .alert(
            "Delete palette?",
            isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
            presenting: deleting
        ) { entry in
            Button("Delete", role: .destructive) {
                do { try library.remove(entry) } catch { errorMessage = error.localizedDescription }
            }
            Button("Cancel", role: .cancel) {}
        } message: { entry in
            Text("Remove “\(entry.name)” from your library? This can’t be undone.")
        }
    }

    @ViewBuilder private func card(_ item: SavedPalette) -> some View {
        if let palette = item.palette {
            VStack(alignment: .leading, spacing: 6) {
                Button {
                    model.load(palette, title: item.name)
                    dismiss()
                } label: {
                    HStack(spacing: 0) {
                        ForEach(palette.colors.indices, id: \.self) { i in
                            palette.colors[i].display
                        }
                    }.frame(height: 86).clipShape(.rect(cornerRadius: 12))
                }
                .buttonStyle(.plain).accessibilityLabel("Open \(item.name)")
                .help("Open \(item.name) in the studio")
                HStack {
                    Text(item.name).font(.headline).lineLimit(1)
                    Spacer()
                    Button(
                        item.favorite ? "Remove favorite" : "Favorite",
                        systemImage: item.favorite ? "star.fill" : "star"
                    ) {
                        var updated = item
                        updated.favorite.toggle()
                        do { try library.save(updated) } catch { errorMessage = error.localizedDescription }
                    }.labelStyle(.iconOnly).buttonStyle(.plain)
                    Menu("Options", systemImage: "ellipsis.circle") {
                        Button("Edit Details…", systemImage: "pencil") { editing = item }
                        Button("Delete…", systemImage: "trash", role: .destructive) { deleting = item }
                    }.labelStyle(.iconOnly).menuStyle(.borderlessButton).fixedSize()
                }
            }
        }
    }
}
