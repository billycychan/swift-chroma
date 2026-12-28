import ChromaCore
import SwiftUI

struct LibrarySheet: View {
    @AppStorage("library.order") private var order = LibraryOrder.newest
    let library: PaletteLibrary
    let model: StudioModel
    @Environment(\.dismiss) private var dismiss
    @State private var search = ""
    @State private var favorites = false
    @State private var editing: SavedPalette?
    @FocusState private var searching: Bool

    var body: some View {
        let matches = order.arranged(library.matching(search, favoritesOnly: favorites))
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Library").font(.system(.largeTitle, design: .rounded, weight: .bold))
                Spacer()
                Button("Done") { dismiss() }.keyboardShortcut(.cancelAction)
            }
            if let message = library.loadError {
                ContentUnavailableView {
                    Label("Couldn’t open the library", systemImage: "exclamationmark.triangle")
                } description: {
                    Text(message).textSelection(.enabled)
                } actions: {
                    Button("Reload", action: library.read)
                }
            } else if library.items.isEmpty {
                ContentUnavailableView {
                    Label("Save your first snapshot", systemImage: "swatchpalette")
                } description: {
                    Text("Save all four appearances on this Mac. Unsaved edits disappear when you quit.")
                } actions: {
                    Button("Save Snapshot…", systemImage: "bookmark", action: saveCurrent)
                        .buttonStyle(.borderedProminent)
                        .keyboardShortcut("s")
                }
            } else {
                HStack {
                    TextField("Search names, collections, modules or hex values", text: $search)
                        .textFieldStyle(.roundedBorder)
                        .focused($searching)
                        .onAppear { searching = true }
                        .onSubmit {
                            if matches.count == 1, let item = matches.first, let palette = item.palette {
                                open(palette, item: item)
                            }
                        }
                    if favorites || library.items.contains(where: \.favorite) {
                        Toggle("Favorites", systemImage: "star.fill", isOn: $favorites)
                            .toggleStyle(.button)
                    }
                }
                .controlSize(.large)
                if matches.isEmpty {
                    ContentUnavailableView {
                        Label(
                            favorites ? "No matching favorites" : "No matching snapshots",
                            systemImage: "magnifyingglass")
                    } actions: {
                        Button(favorites ? "Turn Off Favorites Filter" : "Show All Snapshots") {
                            if !favorites { search = "" }
                            favorites = false
                            searching = true
                        }
                    }
                } else {
                    SavedPaletteGrid(library: library, matches: matches, open: open) { item in
                        editing = item
                    }
                }
            }
        }
        .padding(24)
        .frame(width: 640, height: 520)
        .sheet(item: $editing) { item in
            let creating = !library.items.contains { $0.id == item.id }
            SavePaletteSheet(library: library, entry: item) { name in
                if creating, model.system == item.system {
                    model.rename(name)
                }
            }
        }
    }

    private func saveCurrent() {
        search = ""
        favorites = false
        editing = model.snapshot
    }

    private func open(_ palette: Palette, item: SavedPalette) {
        model.open(item)
        dismiss()
    }
}
