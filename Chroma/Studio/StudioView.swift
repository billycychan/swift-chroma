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
    @State private var searchRequest = 0
    @State private var browsing = false

    init(provider: any PaletteIntentProvider, darkPreview: Bool = false) {
        _model = State(initialValue: StudioModel(provider: provider, darkPreview: darkPreview))
    }

    var body: some View {
        HStack(spacing: 0) {
            if !compact && !model.focusedCanvas {
                TokenBrowser(model: model, searchRequest: searchRequest)
                    .frame(width: 204).background(.bar)
                Divider()
            }
            VStack(spacing: 0) {
                PreviewPanel(model: model)
                if !model.focusedCanvas {
                    Divider()
                    SourceStrip(model: model) { sheet = .palette }
                }
            }.frame(maxWidth: .infinity)
            if !model.focusedCanvas {
                Divider()
                TokenInspector(model: model).frame(width: 272).background(.background)
            }
        }
        .navigationSubtitle(model.title)
        .frame(minWidth: 680, minHeight: 430)
        .onGeometryChange(for: Bool.self) {
            $0.size.width < 970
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
            case .palette:
                PaletteSheet(model: model)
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
        ToolbarItemGroup(placement: .navigation) {
            Button("Find Color", systemImage: "magnifyingglass") {
                model.focusedCanvas = false
                searchRequest += 1
                browsing = compact
            }.keyboardShortcut("f").help("Find a color by name or hex")
                .popover(isPresented: $browsing) {
                    TokenBrowser(model: model, searchRequest: searchRequest) { browsing = false }
                        .frame(width: 255, height: 380)
                }
            Button(
                model.focusedCanvas ? "Show Panels" : "Focus Canvas",
                systemImage: model.focusedCanvas
                    ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right"
            ) {
                model.focusedCanvas.toggle()
            }.keyboardShortcut("f", modifiers: [.command, .option])
                .help("Show or hide the side panels")
        }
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
            Button("Contrast", systemImage: "circle.lefthalf.filled") {
                model.cancel()
                sheet = .contrast
            }.help("Compare and apply colors").keyboardShortcut("k", modifiers: [.command, .shift])
            Button("Extract from Image", systemImage: "photo") { choosingImage = true }
                .keyboardShortcut("i").help("Extract colors from an image")
            Button("Export Snippet", systemImage: "square.and.arrow.up") { sheet = .export }
                .help("Export palette or interface colors").keyboardShortcut(
                    "e", modifiers: [.command, .shift])
        }
        ToolbarSpacer(.fixed, placement: .primaryAction)
        ToolbarItem(placement: .primaryAction) {
            Button(compact ? "Export" : "Export Design System", systemImage: "shippingbox") {
                sheet = .package
            }
            .accessibilityLabel("Export Design System")
            .labelStyle(.titleAndIcon)
            .buttonStyle(.borderedProminent)
            .help("Create a Swift package").keyboardShortcut("e", modifiers: [.command, .option])
        }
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
