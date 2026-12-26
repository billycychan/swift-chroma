import ChromaCore
import ChromaIntelligence
import SwiftUI
import UniformTypeIdentifiers

struct StudioView: View {
    @Environment(\.scenePhase) private var phase
    @Environment(\.undoManager) private var undoManager
    @State private var library = PaletteLibrary()
    @State private var sheet: StudioSheet?
    @State private var choosingImage = false
    @State private var imageError: String?
    @State private var model: StudioModel
    @State private var compact = false
    @State private var settings = false

    init(provider: any PaletteIntentProvider, darkPreview: Bool = false) {
        _model = State(initialValue: StudioModel(provider: provider, darkPreview: darkPreview))
    }

    var body: some View {
        HStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    PromptBar(model: model)
                    PaletteBoard(model: model, edit: edit)
                    ThemeTable(model: model) { sheet = .export }
                }
                .padding(24)
                .frame(maxWidth: 950)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            if !compact {
                Divider()
                PreviewPanel(model: model, settings: $settings, comparing: false) { sheet = .preview }
                    .containerRelativeFrame(.horizontal) { width, _ in
                        min(530, max(350, width * 0.36))
                    }
            }
        }
        .frame(minWidth: 680, minHeight: 430)
        .onGeometryChange(for: Bool.self) {
            $0.size.width < 1000
        } action: {
            compact = $0
        }
        .onChange(of: phase) {
            if phase == .active { model.refreshAvailability() }
        }
        .onAppear {
            model.undoManager = undoManager
            library.read()
        }
        .onDisappear { model.cancel() }
        .sheet(item: $sheet) { route in
            switch route {
            case .edit:
                ColorEditor(color: model.selected, apply: model.edit)
            case .contrast:
                ContrastSheet(
                    palette: model.palette, selection: model.selection, theme: model.theme,
                    apply: model.applyComparison)
            case .library:
                LibrarySheet(library: library, model: model)
            case .save(let entry):
                SavePaletteSheet(library: library, entry: entry) { name in
                    if model.palette == entry.palette && model.theme == entry.theme { model.rename(name) }
                }
            case .package:
                DesignExportSheet(system: model.system)
            case .export:
                ExportSheet(palette: model.palette, theme: model.theme)
            case .image(let url):
                ImageImportSheet(url: url, model: model)
            case .preview:
                PreviewPanel(model: model, settings: $settings, comparing: true) { sheet = nil }
                    .frame(width: 648).frame(minHeight: 430, idealHeight: 744)
            }
        }
        .fileImporter(isPresented: $choosingImage, allowedContentTypes: [.image]) { result in
            switch result {
            case .success(let url): sheet = .image(url)
            case .failure(let error): imageError = error.localizedDescription
            }
        }
        .alert("Couldn’t open image", item: $imageError) { _ in
            Button("OK", role: .cancel) {}
        } message: { error in
            Text(error)
        }
        .toolbar { actions }
    }

    @ToolbarContentBuilder private var actions: some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            Button("Library", systemImage: "books.vertical") { sheet = .library }
                .keyboardShortcut("l").help("Open saved palettes")
            Button("Save", systemImage: "bookmark") {
                let entry = SavedPalette(name: model.title, palette: model.palette, theme: model.theme)
                sheet = .save(entry)
            }.keyboardShortcut("s").help("Save palette and interface colors to the library")
        }
        ToolbarSpacer(.fixed, placement: .primaryAction)
        ToolbarItemGroup(placement: .primaryAction) {
            if compact {
                Button("iOS Preview", systemImage: "iphone") { sheet = .preview }
                    .labelStyle(.iconOnly).help("Compare light and dark interface colors")
                    .keyboardShortcut("p", modifiers: [.command, .shift])
            }
            Button("Contrast", systemImage: "circle.lefthalf.filled") {
                model.cancel()
                sheet = .contrast
            }.help("Compare and apply colors").keyboardShortcut("k", modifiers: [.command, .shift])
            Button("Extract from Image", systemImage: "photo") { choosingImage = true }
                .keyboardShortcut("i").help("Extract colors from an image")
            Button("Export Design System", systemImage: "shippingbox") { sheet = .package }
                .help("Create a Swift package").keyboardShortcut("e", modifiers: [.command, .option])
            Button("Export Snippet", systemImage: "square.and.arrow.up") { sheet = .export }
                .help("Export palette or interface colors").keyboardShortcut(
                    "e", modifiers: [.command, .shift])
        }
        ToolbarSpacer(.fixed, placement: .primaryAction)
        ToolbarItem(placement: .primaryAction) {
            Button("Generate", systemImage: "shuffle", action: model.generate)
                .labelStyle(.titleAndIcon)
                .buttonStyle(.borderedProminent)
                .disabled(model.allLocked)
                .help(model.allLocked ? "Unlock a color first" : "Generate a new palette without AI")
                .keyboardShortcut("g")
        }
    }

    private func edit() {
        model.cancel()
        sheet = .edit
    }
}

#Preview("Studio") {
    StudioView(provider: ApplePaletteProvider())
        .frame(width: 1140, height: 748)
}

#Preview("Dark studio") {
    StudioView(provider: ApplePaletteProvider(), darkPreview: true)
        .frame(width: 1080, height: 740)
        .preferredColorScheme(.dark)
}

#Preview("Chroma") {
    StudioView(provider: ApplePaletteProvider())
        .frame(width: 680, height: 450)
}
