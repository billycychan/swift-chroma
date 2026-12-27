import ChromaCore
import SwiftUI

struct SourceStrip: View {
    let model: StudioModel
    let open: () -> Void
    let openBrand: () -> Void
    @State private var proposal: DirectionProposal?

    var body: some View {
        HStack(spacing: 10) {
            Button("Brand", action: openBrand).fixedSize().keyboardShortcut("b")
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
                    .buttonStyle(.plain).draggable(color.hex)
                    .help("\(BrandFamily.sourceOrder[index].rawValue.capitalized) source · \(color.hex)")
                    .keyboardShortcut(KeyEquivalent(Character(String(index + 1))))
                    .accessibilityLabel(
                        "Swatch \(index + 1), \(BrandFamily.sourceOrder[index].rawValue), \(color.hex)"
                    )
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
            Button("Generate", systemImage: "shuffle") { model.generate { proposal = $0 } }
                .labelStyle(.iconOnly).keyboardShortcut("g").disabled(model.allLocked)
                .help("Generate a new palette locally")
        }.padding(.horizontal, 14).padding(.vertical, 12).background { StudioPanel() }
            .sheet(item: $proposal) { candidate in
                DirectionReview(model: model, proposal: candidate)
            }
    }
}

struct PaletteSheet: View {
    let model: StudioModel
    @State private var branding = false
    @State private var editing = false
    @State private var proposal: DirectionProposal?
    @State private var exporting = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                PromptBar(model: model) { proposal = $0 }
                PaletteBoard(model: model, edit: { editing = true }, openBrand: { branding = true })
                ThemeTable(model: model) { exporting = true }
            }.padding(24)
        }
        .frame(minWidth: 660, idealWidth: 860, minHeight: 372, idealHeight: 704)
        .safeAreaInset(edge: .bottom) {
            HStack {
                Button("Generate", systemImage: "shuffle") { model.generate { proposal = $0 } }
                    .disabled(model.allLocked).keyboardShortcut("g")
                PromptOptions(model: model)
                if model.useSelectedBase { Text(model.selected.hex).monospaced() }
                if let harmony = model.harmony { Text(harmony.name) }
                Spacer()
                Button("Done") { dismiss() }.keyboardShortcut(.defaultAction)
            }.padding().background(.bar)
        }
        .onDisappear { model.cancel() }
        .sheet(item: $proposal) { candidate in
            DirectionReview(model: model, proposal: candidate)
        }
        .sheet(isPresented: $editing) { ColorEditor(color: model.selected, apply: model.edit) }
        .sheet(isPresented: $branding) { BrandEditor(model: model) }
        .sheet(isPresented: $exporting) { ExportSheet(palette: model.palette, theme: model.theme) }
    }
}
