import ChromaCore
import SwiftUI

struct SavedPaletteGrid: View {
    let library: PaletteLibrary
    let matches: [SavedPalette]
    let open: (Palette, SavedPalette) -> Void
    let edit: (SavedPalette) -> Void
    @State private var errorMessage: String?

    var body: some View {
        if let errorMessage {
            Text(errorMessage).foregroundStyle(.red).textSelection(.enabled)
        }
        let groups = Dictionary(grouping: matches, by: \.collection)
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                ForEach(
                    groups.keys.sorted { $0.localizedStandardCompare($1) == .orderedAscending },
                    id: \.self
                ) { group in
                    let items = groups[group] ?? []
                    if !group.isEmpty || groups.count > 1 {
                        HStack {
                            Text(group.isEmpty ? "Unfiled" : group)
                                .lineLimit(1)
                            Text(items.count, format: .number).monospacedDigit()
                        }
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        .accessibilityElement(children: .combine)
                        .accessibilityAddTraits(.isHeader)
                    }
                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 240), spacing: 18)], spacing: 18
                    ) {
                        ForEach(items) { item in
                            SavedPaletteCard(
                                item: item,
                                open: { open($0, item) },
                                favorite: { toggleFavorite(item) },
                                edit: { edit(item) },
                                remove: { remove(item) })
                        }
                    }
                    .padding(.bottom, 6)
                }
            }
            .padding(4)
        }
    }

    private func toggleFavorite(_ item: SavedPalette) {
        var updated = item
        updated.favorite.toggle()
        do {
            try library.save(updated)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func remove(_ item: SavedPalette) {
        do {
            try library.remove(item)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
