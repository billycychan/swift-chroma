import ChromaCore
import SwiftUI

struct SavedPaletteCard: View {
    let item: SavedPalette
    let open: (Palette) -> Void
    let favorite: () -> Void
    let edit: () -> Void
    let remove: () -> Void
    @State private var confirmingDeletion = false

    var body: some View {
        if let palette = item.palette {
            let hex = palette.colors.map(\.hex).joined(separator: ", ")
            VStack(alignment: .leading, spacing: 6) {
                Button {
                    open(palette)
                } label: {
                    SavedPalettePreview(palette: palette, theme: item.theme)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open \(item.name)")
                .accessibilityValue(hex)
                .help("Open \(item.name) in the studio")
                HStack(spacing: 10) {
                    Text(item.name)
                        .font(.headline)
                        .lineLimit(1)
                        .help(item.name)
                    Spacer(minLength: 0)
                    CopyButton(value: hex) { status in
                        let symbol = status == "Copied" ? "checkmark" : "exclamationmark.triangle"
                        Label(
                            status ?? "Copy all hex values",
                            systemImage: status == nil ? "doc.on.doc" : symbol)
                    }
                    .help("Copy all five hex values")
                    Button(
                        item.favorite ? "Remove favorite" : "Add to favorites",
                        systemImage: item.favorite ? "star.fill" : "star",
                        action: favorite
                    )
                    .foregroundStyle(item.favorite ? Color.accentColor : Color.primary)
                    .help(item.favorite ? "Remove from favorites" : "Add to favorites")
                    Menu("Options for \(item.name)", systemImage: "ellipsis.circle") {
                        Button("Edit Details…", systemImage: "pencil", action: edit)
                        Button("Delete…", systemImage: "trash", role: .destructive) {
                            confirmingDeletion = true
                        }
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                }
                .buttonStyle(.borderless)
                .labelStyle(.iconOnly)
            }
            .alert("Delete snapshot?", isPresented: $confirmingDeletion) {
                Button("Delete", role: .destructive, action: remove)
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Remove “\(item.name)” from your library? This can’t be undone.")
            }
        }
    }
}
