import ChromaCore
import ChromaIntelligence
import SwiftUI
import UniformTypeIdentifiers

struct StudioView: View {
    @Environment(\.scenePhase) private var phase
    @Environment(\.undoManager) private var undoManager
    @State private var checkingContrast = false
    @State private var library = PaletteLibrary()
    @State private var saving: SavedPalette?
    @State private var browsing = false
    @State private var choosingImage = false
    @State private var image: ImageRequest?
    @State private var imageError: String?
    private struct ImageRequest: Identifiable {
        let id = UUID()
        let url: URL
    }
    @State private var exporting = false
    @State private var editing = false
    @State private var model: StudioModel
    @State private var showingScale = false

    init(provider: any PaletteIntentProvider) {
        _model = State(initialValue: StudioModel(provider: provider))
    }

    private var colors: [RGB] { model.palette.colors }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            PromptBar(model: model)
            HStack {
                Text(model.title).font(.system(.title, design: .rounded, weight: .bold)).lineLimit(1).help(
                    model.title)
                Spacer()
                if !model.locked.isEmpty {
                    Text("\(model.locked.count) locked").foregroundStyle(.secondary)
                }
                ControlGroup {
                    Button("Move left", systemImage: "arrow.left") { model.move(model.selection, by: -1) }
                        .disabled(model.selection == 0).help("Move selected color left")
                    Button("Move right", systemImage: "arrow.right") { model.move(model.selection, by: 1) }
                        .disabled(model.selection == colors.count - 1).help("Move selected color right")
                }.labelsHidden()
                Button("Edit", systemImage: "slider.horizontal.3", action: edit)
                    .keyboardShortcut("e")
            }
            HStack(spacing: 8) {
                ForEach(colors.indices, id: \.self) { index in
                    Swatch(color: colors[index], index: index, model: model, edit: edit)
                }
            }
            .frame(minHeight: 210)
            Inspector(color: colors[model.selection], showingScale: $showingScale)
                .onChange(of: model.selection) { showingScale = false }
                .onChange(of: model.palette) { showingScale = false }
        }
        .padding(24)
        .frame(minWidth: 680, minHeight: 400)
        .onChange(of: phase) {
            if phase == .active { model.refreshAvailability() }
        }
        .onAppear {
            model.undoManager = undoManager
            library.read()
        }
        .sheet(isPresented: $editing) { ColorEditor(color: model.selected, apply: model.edit) }
        .sheet(isPresented: $checkingContrast) {
            ContrastSheet(palette: model.palette, selection: model.selection)
                .id(model.palette.colors)
        }
        .sheet(isPresented: $browsing) { LibrarySheet(library: library, model: model) }
        .sheet(item: $saving) { entry in
            SavePaletteSheet(library: library, entry: entry) { name in
                if model.palette == entry.palette { model.rename(name) }
            }
        }
        .sheet(isPresented: $exporting) { ExportSheet(palette: model.palette) }
        .fileImporter(isPresented: $choosingImage, allowedContentTypes: [.image]) { result in
            switch result {
            case .success(let url): image = ImageRequest(url: url)
            case .failure(let error): imageError = error.localizedDescription
            }
        }
        .sheet(item: $image) { request in ImageImportSheet(url: request.url, model: model) }
        .alert(
            "Couldn’t open image",
            isPresented: Binding(get: { imageError != nil }, set: { if !$0 { imageError = nil } })
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(imageError ?? "")
        }
        .onDisappear { model.cancel() }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button("Library", systemImage: "books.vertical") { browsing = true }
                    .keyboardShortcut("l").help("Open saved palettes")
                Button("Save", systemImage: "bookmark") {
                    saving = SavedPalette(name: model.title, palette: model.palette)
                }.keyboardShortcut("s").help("Save a copy to the library")
            }
            ToolbarSpacer(.fixed, placement: .primaryAction)
            ToolbarItemGroup(placement: .primaryAction) {
                Button("Contrast", systemImage: "circle.lefthalf.filled") {
                    checkingContrast = true
                }.help("Contrast and interface previews").keyboardShortcut(
                    "k", modifiers: [.command, .shift])
                Button("Extract from Image", systemImage: "photo") { choosingImage = true }
                    .keyboardShortcut("i").help("Extract colors from an image")
                Button("Export", systemImage: "square.and.arrow.up") { exporting = true }
                    .help("Export palette").keyboardShortcut("e", modifiers: [.command, .shift])
            }
            ToolbarSpacer(.fixed, placement: .primaryAction)
            ToolbarItemGroup(placement: .primaryAction) {
                Button(action: model.generate) {
                    Label("Generate", systemImage: "shuffle")
                }
                .labelStyle(.titleAndIcon)
                .buttonStyle(.borderedProminent)
                .disabled(model.allLocked)
                .help(model.allLocked ? "Unlock a color first" : "Generate a new palette without AI")
                .keyboardShortcut("g", modifiers: .command)
            }
        }
    }
    private func edit() {
        model.cancel()
        editing = true
    }
}

private struct Inspector: View {
    let color: RGB
    @Binding var showingScale: Bool

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 12)
                .fill(color.display)
                .frame(width: 50, height: 50)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(.primary.opacity(0.1)))
            VStack(alignment: .leading, spacing: 5) {
                Text("Hex").foregroundStyle(.secondary)
                Text(color.hex).font(.system(.title2, design: .monospaced, weight: .medium))
                    .textSelection(.enabled)
            }
            Divider().frame(height: 38)
            channel("Red", color.red)
            channel("Green", color.green)
            channel("Blue", color.blue)
            Spacer()
            Button {
                showingScale.toggle()
            } label: {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) {
                        let scale = PerceptualScale(color)
                        HStack(spacing: 0) {
                            ForEach(scale.colors.indices, id: \.self) { index in
                                scale.colors[index].display.frame(width: 13, height: 17)
                            }
                        }
                        .clipShape(.rect(cornerRadius: 5))
                        .overlay(RoundedRectangle(cornerRadius: 5).stroke(.primary.opacity(0.12)))
                        Text("Scale")
                    }.fixedSize()
                    Label("Scale", systemImage: "swatchpalette")
                }
            }
            .accessibilityLabel("Show perceptual scale")
            .help("Inspect OKLCH and copy shades")
            .controlSize(.large)
            .popover(isPresented: $showingScale) { ScalePopover(color: color) }
            CopyButton(value: color.hex) { status in
                Label(status ?? "Copy Hex", systemImage: status == "Copied" ? "checkmark" : "doc.on.doc")
            }
            .keyboardShortcut("c", modifiers: [.command, .shift])
            .controlSize(.large)
            .help("Copy selected hex (⇧⌘C)")
        }
    }

    private func channel(_ label: String, _ value: UInt8) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).foregroundStyle(.secondary)
            Text(String(value)).font(.title3.monospacedDigit())
        }
        .frame(minWidth: 48, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Studio") {
    StudioView(provider: ApplePaletteProvider())
        .frame(width: 930, height: 530)
}

#Preview("Compact dark studio") {
    StudioView(provider: ApplePaletteProvider())
        .frame(width: 680, height: 430)
        .preferredColorScheme(.dark)
}
