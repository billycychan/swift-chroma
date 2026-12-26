import ChromaCore
import SwiftUI

struct LibrarySheet: View {
    let library: PaletteLibrary
    let model: StudioModel
    @Environment(\.dismiss) private var dismiss
    @State private var search = ""
    @State private var favorites = false
    @State private var editing: SavedPalette?
    @FocusState private var searching: Bool

    private var results: [SavedPalette] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return library.items.filter { (!favorites || $0.favorite) && $0.matches(query) }
    }

    var body: some View {
        let matches = results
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
                    Label("Save your first palette", systemImage: "swatchpalette")
                } description: {
                    Text("Keep the five colors and both appearances together on this Mac.")
                } actions: {
                    Button("Save Current Palette…", systemImage: "bookmark", action: saveCurrent)
                        .buttonStyle(.borderedProminent)
                        .keyboardShortcut("s")
                }
            } else {
                HStack {
                    TextField("Search names, collections or hex values", text: $search)
                        .textFieldStyle(.roundedBorder)
                        .focused($searching)
                        .onAppear { searching = true }
                        .onSubmit {
                            if matches.count == 1, let item = matches.first, let palette = item.palette {
                                open(palette, item: item)
                            }
                        }
                    Toggle("Favorites", systemImage: "star.fill", isOn: $favorites)
                        .toggleStyle(.button)
                }
                .controlSize(.large)
                if matches.isEmpty {
                    ContentUnavailableView {
                        Label("No matching palettes", systemImage: "magnifyingglass")
                    } actions: {
                        Button("Show All Palettes") {
                            search = ""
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
                if creating, model.palette == item.palette, model.theme == item.theme {
                    model.rename(name)
                }
            }
        }
    }

    private func saveCurrent() {
        search = ""
        favorites = false
        editing = SavedPalette(name: model.title, palette: model.palette, theme: model.theme)
    }

    private func open(_ palette: Palette, item: SavedPalette) {
        model.load(palette, title: item.name, theme: item.theme)
        dismiss()
    }
}
