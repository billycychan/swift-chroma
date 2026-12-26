import ChromaCore
import SwiftUI

struct CatalogPreview: View {
    let output: PaletteExport

    var body: some View {
        ScrollView {
            Grid(alignment: .leading, horizontalSpacing: 24, verticalSpacing: 12) {
                GridRow {
                    Text("Asset name").frame(maxWidth: .infinity, alignment: .leading)
                    Label("Any", systemImage: "sun.max")
                    if output.isTheme {
                        Label("Dark", systemImage: "moon")
                    }
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
                Divider()
                ForEach(output.entries) { entry in
                    GridRow {
                        Text(entry.name)
                            .font(.body.monospaced())
                            .lineLimit(1)
                            .truncationMode(.middle)
                            .help(entry.name)
                        CatalogSwatch(color: entry.light, dark: false)
                        if let dark = entry.dark {
                            CatalogSwatch(color: dark, dark: true)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(16)
            .textSelection(.enabled)
        }
    }
}

private struct CatalogSwatch: View {
    let color: RGB
    let dark: Bool

    var body: some View {
        HStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(color.display)
                .stroke(.primary.opacity(0.14), lineWidth: 1)
                .frame(width: 38, height: 24)
                .accessibilityHidden(true)
            Text(color.hex).font(.body.monospaced())
        }
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(dark ? "Dark" : "Any appearance")
        .accessibilityValue(color.hex)
    }
}
