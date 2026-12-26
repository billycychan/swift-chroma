import SwiftUI

struct SavePaletteSheet: View {
    let library: PaletteLibrary
    @State var entry: SavedPalette
    var onSave: (String) -> Void = { _ in }
    @Environment(\.dismiss) private var dismiss
    @State private var errorMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(library.items.contains(where: { $0.id == entry.id }) ? "Edit details" : "Save palette")
                .font(.title2.bold())
            if let palette = entry.palette {
                HStack(spacing: 0) {
                    ForEach(palette.colors.indices, id: \.self) { i in
                        palette.colors[i].display
                    }
                }
                .frame(height: 82)
                .clipShape(.rect(cornerRadius: 12))
            }
            Grid(alignment: .leading, verticalSpacing: 12) {
                GridRow {
                    Text("Name")
                    TextField("Palette name", text: $entry.name)
                }
                GridRow {
                    Text("Collection")
                    HStack {
                        TextField("Optional", text: $entry.collection)
                        let groups = Set(library.items.map(\.collection)).subtracting([""]).sorted()
                        if !groups.isEmpty {
                            Menu("Choose", systemImage: "folder") {
                                ForEach(groups, id: \.self) { group in
                                    Button(group) { entry.collection = group }
                                }
                            }.labelStyle(.iconOnly).fixedSize()
                        }
                    }
                }
            }
            Toggle("Add to favorites", isOn: $entry.favorite)
            if let message = library.loadError ?? errorMessage {
                Text(message).foregroundStyle(.red).textSelection(.enabled)
            }
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Save") {
                    do {
                        try library.save(entry)
                        onSave(entry.name.trimmingCharacters(in: .whitespacesAndNewlines))
                        dismiss()
                    } catch { errorMessage = error.localizedDescription }
                }.keyboardShortcut(.defaultAction)
                    .disabled(
                        entry.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            || library.loadError != nil)
            }
        }
        .padding(24).frame(width: 410)
    }
}
