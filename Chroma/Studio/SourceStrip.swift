import ChromaCore
import SwiftUI

struct SourceStrip: View {
    let model: StudioModel
    let open: () -> Void
    @State private var branding = false

    var body: some View {
        HStack(spacing: 10) {
            Button("Brand") { branding = true }.fixedSize()
                .keyboardShortcut("b").popover(isPresented: $branding) { BrandEditor(model: model) }
            Spacer(minLength: 0)
            HStack(spacing: 5) {
                ForEach(model.palette.colors.indices, id: \.self) { index in
                    let color = model.palette.colors[index]
                    Button {
                        model.selection = index
                    } label: {
                        RoundedRectangle(cornerRadius: 8).fill(color.display).stroke(.primary.opacity(0.13))
                            .frame(minWidth: 22, maxWidth: 32, minHeight: 32, maxHeight: 32)
                            .overlay {
                                if model.locked.contains(index) {
                                    Image(systemName: "lock.fill").foregroundStyle(color.ink)
                                }
                            }
                            .padding(2)
                            .overlay {
                                if index == model.selection {
                                    RoundedRectangle(cornerRadius: 10).stroke(.primary, lineWidth: 1.5)
                                }
                            }
                    }
                    .buttonStyle(.plain).draggable(color.hex).help(color.hex)
                    .keyboardShortcut(KeyEquivalent(Character(String(index + 1))))
                    .accessibilityLabel("Swatch \(index + 1), \(color.hex)")
                    .accessibilityAddTraits(index == model.selection ? .isSelected : [])
                    .contextMenu {
                        Button(model.locked.contains(index) ? "Unlock" : "Lock") { model.toggleLock(index) }
                        CopyButton(value: color.hex) { _ in Text("Copy \(color.hex)") }
                    }
                }
            }
            Spacer(minLength: 0)
            Button("Palette", systemImage: "slider.horizontal.3", action: open).labelStyle(.iconOnly)
                .keyboardShortcut("e").help("Edit palette, prompt and interface colors")
            Button("Generate", systemImage: "shuffle", action: model.generate)
                .labelStyle(.iconOnly).keyboardShortcut("g").disabled(model.allLocked)
                .help("Generate a new palette locally")
        }.padding(.horizontal, 14).padding(.vertical, 12).background(.bar)
    }
}

struct PaletteSheet: View {
    let model: StudioModel
    @State private var editing = false
    @State private var exporting = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                PromptBar(model: model)
                PaletteBoard(model: model) { editing = true }
                ThemeTable(model: model) { exporting = true }
            }.padding(24)
        }
        .frame(minWidth: 660, idealWidth: 860, minHeight: 372, idealHeight: 704)
        .safeAreaInset(edge: .bottom) {
            HStack {
                Button("Generate", systemImage: "shuffle", action: model.generate)
                    .disabled(model.allLocked).keyboardShortcut("g")
                Spacer()
                Button("Done") { dismiss() }.keyboardShortcut(.defaultAction)
            }.padding().background(.bar)
        }
        .sheet(isPresented: $editing) { ColorEditor(color: model.selected, apply: model.edit) }
        .sheet(isPresented: $exporting) { ExportSheet(palette: model.palette, theme: model.theme) }
    }
}
