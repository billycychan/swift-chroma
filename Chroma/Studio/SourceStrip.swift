import ChromaCore
import SwiftUI

struct SourceStrip: View {
    private var copy = CopyPreferences()
    let model: StudioModel
    let compact: Bool
    let open: () -> Void
    let openBrand: () -> Void
    @State private var exportingSource = false
    @State private var proposal: DirectionProposal?
    @State private var editing = false

    var body: some View {
        HStack(spacing: compact ? 8 : 14) {
            VStack(alignment: .leading, spacing: 5) {
                Button("Palette", systemImage: "slider.horizontal.3", action: open)
                    .font(.headline)
                    .keyboardShortcut("e").help("Edit the palette, use prompts or assign interface colors")
                HStack(spacing: 6) {
                    Button("Brand", action: openBrand).keyboardShortcut("b")
                        .help("Build from one color")
                    generate
                }.buttonStyle(.bordered).controlSize(.small)
            }.buttonStyle(.plain).fixedSize()
            HStack(spacing: 6) {
                ForEach(model.palette.colors.indices, id: \.self) { index in
                    swatch(index)
                }
            }
            VStack(alignment: .leading, spacing: 5) {
                let locked = model.locked.contains(model.selection)
                HStack(spacing: 10) {
                    Button("Edit", systemImage: "pencil") { editing = true }
                        .help("Edit selected source color")
                    Button(locked ? "Unlock" : "Lock", systemImage: locked ? "lock.fill" : "lock.open") {
                        model.toggleLock(model.selection)
                    }
                    .labelStyle(.iconOnly)
                    .help(locked ? "Unlock selected source" : "Keep selected source during generation")
                }
                CopyButton(value: copy.value(model.selected)) { status in
                    Label(
                        status ?? model.selected.hex,
                        systemImage: status == "Copied" ? "checkmark" : "doc.on.doc"
                    )
                    .font(.callout.monospaced())
                }
                .keyboardShortcut("c", modifiers: [.command, .shift])
                .accessibilityLabel("Copy selected source as \(copy.format.rawValue), \(model.selected.hex)")
                .help("Copy selected source as \(copy.format.rawValue) (⇧⌘C)")
            }.buttonStyle(.plain).frame(width: 90)
        }
        .padding(.horizontal, compact ? 12 : 18).padding(.vertical, 11)
        .background { StudioPanel() }
        .sheet(isPresented: $exportingSource) {
            SwiftFileSheet(model: model, including: .swatch(BrandFamily.sourceOrder[model.selection]))
        }
        .sheet(item: $proposal) { candidate in
            DirectionReview(model: model, proposal: candidate)
        }
        .sheet(isPresented: $editing) { ColorEditor(color: model.selected, apply: model.edit) }
    }

    @ViewBuilder private var generate: some View {
        if model.allLocked {
            Button("Unlock") { model.toggleLock(model.selection) }
                .help("All sources are locked. Unlock this color to generate again.")
        } else {
            Button("Generate", systemImage: "shuffle") { model.generate { proposal = $0 } }
                .keyboardShortcut("g").help("Review a new palette generated on this Mac")
        }
    }

    private func swatch(_ index: Int) -> some View {
        let color = model.palette.colors[index]
        let name = BrandFamily.sourceOrder[index].rawValue.capitalized
        let selected = index == model.selection
        let locked = model.locked.contains(index)
        return Button {
            model.selectSource(index)
        } label: {
            sourceLabel(color, index: index, selected: selected, locked: locked)
        }
        .buttonStyle(.plain).draggable(color.hex)
        .keyboardShortcut(KeyEquivalent(Character(String(index + 1))))
        .accessibilityLabel("\(name) source, \(color.shadeName), \(color.hex)")
        .accessibilityValue(locked ? "Locked" : "Unlocked")
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityAction(named: "Edit") {
            model.selectSource(index)
            editing = true
        }
        .accessibilityAction(named: Text(locked ? "Unlock" : "Lock")) { model.toggleLock(index) }
        .help("\(name) · \(color.hex)\nSelect or drag to an appearance")
        .contextMenu {
            Button("Edit Color…") {
                model.selectSource(index)
                editing = true
            }
            Button(locked ? "Unlock" : "Lock") { model.toggleLock(index) }
            Button("Use in Xcode…", systemImage: "swift") {
                model.selectSource(index)
                exportingSource = true
            }
            CopyButton(value: color.hex) { _ in Text("Copy \(color.hex)") }
        }
    }

    private func sourceLabel(_ color: RGB, index: Int, selected: Bool, locked: Bool) -> some View {
        let name = BrandFamily.sourceOrder[index].rawValue.capitalized
        return VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Text(compact ? "0\(index + 1)" : name)
                    .lineLimit(1).minimumScaleFactor(0.8)
                Spacer(minLength: 0)
                if locked { Image(systemName: "lock.fill") }
                if selected { Image(systemName: "checkmark.circle.fill") }
            }.font(.callout.weight(.semibold))
            Text(color.hex).font(.callout.monospaced()).lineLimit(1).minimumScaleFactor(0.85)
        }
        .foregroundStyle(color.ink)
        .padding(.horizontal, compact ? 7 : 12)
        .frame(maxWidth: .infinity, minHeight: 52)
        .background(color.display, in: .rect(cornerRadius: 10))
        .overlay { RoundedRectangle(cornerRadius: 10).strokeBorder(.primary.opacity(0.13)) }
        .overlay {
            if selected {
                RoundedRectangle(cornerRadius: 13).strokeBorder(.primary, lineWidth: 2).padding(-3)
            }
        }
        .contentShape(.rect)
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
                if model.allLocked {
                    Button("Unlock Selected") { model.toggleLock(model.selection) }
                    Text("Unlock a color to generate.").foregroundStyle(.secondary)
                } else {
                    Button("Generate", systemImage: "shuffle") { model.generate { proposal = $0 } }
                        .keyboardShortcut("g")
                }
                PromptOptions(model: model)
                if !model.allLocked {
                    if model.useSelectedBase { Text(model.selected.hex).monospaced() }
                    if let harmony = model.harmony { Text(harmony.name) }
                }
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
        .sheet(isPresented: $exporting) {
            let file = model.swiftFile
            let roles = ThemeRole.allCases.map { SwiftColor.role($0.token) }
            let selection = roles.reduce(file?.record.selection ?? SwiftSelection([])) { $0.including($1) }
            SwiftFileSheet(model: model, location: file, initial: selection)
        }
    }
}
