import ChromaCore
import ChromaIntelligence
import SwiftUI
import UniformTypeIdentifiers

struct StudioView: View {
    @Environment(\.scenePhase) private var phase
    @Environment(\.undoManager) private var undoManager
    @State private var library = PaletteLibrary()
    @State private var sheet: StudioSheet?
    @State private var importing = false
    @State private var catalog = false
    @State private var importError: String?
    @State private var model: StudioModel
    @State private var compact = false
    @State private var searchRequest = 0
    @State private var browsing = false
    @State private var exporting = false
    @State private var exportError: String?
    @State private var exported = false

    init(provider: any PaletteIntentProvider, darkPreview: Bool = false) {
        _model = State(initialValue: StudioModel(provider: provider, darkPreview: darkPreview))
    }

    var body: some View {
        HStack(spacing: 0) {
            if !model.focusedCanvas {
                TokenMap(model: model, compact: compact)
                    .frame(width: compact ? 292 : 316)
                    .background { StudioPanel() }
                Divider()
            }
            VStack(spacing: 0) {
                PreviewPanel(model: model)
                if !model.focusedCanvas {
                    Divider()
                    SourceStrip(model: model, open: { sheet = .palette }, openBrand: { sheet = .brand })
                }
            }.frame(maxWidth: .infinity)
            if !compact && !model.focusedCanvas {
                Divider()
                TokenInspector(model: model).frame(width: 278).background { StudioPanel() }
            }
        }
        .background { StudioBackdrop() }
        .containerBackground(.clear, for: .window)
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
            case .brand:
                BrandEditor(model: model)
            case .contrast:
                AccessibilityReport(model: model)
            case .library:
                LibrarySheet(library: library, model: model)
            case .save(let entry):
                SavePaletteSheet(library: library, entry: entry) { name in
                    if model.system == entry.system { model.rename(name) }
                }
            case .package:
                StudioExportSheet(model: model, scope: .package)
            case .export:
                StudioExportSheet(model: model, scope: .theme)
            case .catalog(let url):
                CatalogImportSheet(url: url, system: model.system) { draft in
                    model.updateSystem(draft, action: "Import Color Assets")
                }
            case .image(let url):
                ImageImportSheet(url: url, model: model)
            }
        }
        .fileImporter(
            isPresented: $importing,
            allowedContentTypes: catalog
                ? [UTType(filenameExtension: "xcassets") ?? .package, .folder] : [.image]
        ) { result in
            switch result {
            case .success(let url):
                model.cancel()
                sheet = catalog ? .catalog(url) : .image(url)
            case .failure(let error): importError = error.localizedDescription
            }
        }
        .alert("Couldn’t open file", item: $importError) { _ in
            Button("OK", role: .cancel) {}
        } message: { error in
            Text(error)
        }
        .alert("Couldn’t update package", item: $exportError) { _ in
            Button("Choose Another Folder…") { sheet = .package }
            Button("Cancel", role: .cancel) {}
        } message: { message in
            Text(message)
        }
        .task(id: exported) {
            if exported {
                try? await Task.sleep(for: .seconds(2))
                exported = false
            }
        }
        .toolbar { actions }
    }

    private func export() {
        guard let directory = model.exportDirectory else {
            sheet = .package
            return
        }
        guard !exporting else { return }
        exporting = true
        let package = DesignPackage(system: model.system, name: model.options.module)
        Task {
            defer { exporting = false }
            do {
                _ = try await Task.detached { try package.regenerate(in: directory) }.value
                exported = true
                AccessibilityNotification.Announcement("Package updated").post()
            } catch { exportError = error.localizedDescription }
        }
    }

    @ToolbarContentBuilder private var actions: some ToolbarContent {
        ToolbarItemGroup(placement: .navigation) {
            Button("Find Color", systemImage: "magnifyingglass") {
                model.focusedCanvas = false
                searchRequest += 1
                browsing = true
            }.keyboardShortcut("f").help("Find a color by name or hex")
                .popover(isPresented: $browsing) {
                    TokenBrowser(model: model, searchRequest: searchRequest) { browsing = false }
                        .frame(width: 270, height: 380)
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
        ToolbarItem(placement: .navigation) {
            StudioAppearanceButton()
        }
        ToolbarItemGroup(placement: .primaryAction) {
            Button("Library", systemImage: "books.vertical") { sheet = .library }
                .keyboardShortcut("l").help("Open saved snapshots")
            Button("Save Snapshot", systemImage: "bookmark") {
                let entry = model.snapshot
                sheet = .save(entry)
            }.keyboardShortcut("s").help("Save a project snapshot to the library")
        }
        ToolbarSpacer(.fixed, placement: .primaryAction)
        ToolbarItemGroup(placement: .primaryAction) {
            Button("Contrast", systemImage: "circle.lefthalf.filled") {
                model.cancel()
                sheet = .contrast
            }.help("Review contrast and open Pair Lab").keyboardShortcut("k", modifiers: [.command, .shift])
            Menu("Import", systemImage: "square.and.arrow.down") {
                Button("Extract from Image…", systemImage: "photo") {
                    catalog = false
                    importing = true
                }.keyboardShortcut("i")
                Button("Import Color Assets…", systemImage: "square.stack.3d.up") {
                    catalog = true
                    importing = true
                }.keyboardShortcut("i", modifiers: [.command, .option])
            }.help("Choose a local image or Xcode asset catalog")
            Button("Export Snippet", systemImage: "square.and.arrow.up") { sheet = .export }
                .help("Export palette or interface colors").keyboardShortcut(
                    "e", modifiers: [.command, .shift])
        }
        ToolbarSpacer(.fixed, placement: .primaryAction)
        ToolbarItem(placement: .primaryAction) {
            Button(
                exported
                    ? (compact ? "Updated" : "Package Updated")
                    : (compact ? "Export" : "Export Design System"),
                systemImage: exported ? "checkmark" : "shippingbox"
            ) {
                export()
            }
            .accessibilityLabel(exported ? "Package Updated" : "Export Design System")
            .disabled(exporting)
            .contextMenu {
                Button("Export As…") { sheet = .package }
            }
            .labelStyle(.titleAndIcon)
            .buttonStyle(.borderedProminent)
            .help(
                model.exportDirectory.map {
                    "Update " + $0.appending(path: model.options.module).path + " · Right-click for Export As"
                } ?? "Create a Swift package"
            ).keyboardShortcut("e", modifiers: [.command, .option])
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

#if DEBUG
    extension StudioView {
        fileprivate init(example: Token, on screen: SummitScreen) {
            let model = StudioModel(provider: ApplePaletteProvider())
            model.inspect(example, in: .light)
            model.showUsage(on: screen)
            _model = State(initialValue: model)
        }
    }

    #Preview("Mac selection") {
        StudioView(example: .selectionBackground, on: .detail)
            .frame(width: 1260, height: 740)
    }

    #Preview("Bookmark action") {
        StudioView(example: .actionDestructive, on: .list)
            .frame(width: 1190, height: 760)
    }
#endif

struct StudioExportSheet: View {
    let model: StudioModel
    let scope: ExportScope

    var body: some View {
        ExportSheet(system: model.system, name: model.options.module, scope: scope) { name, directory in
            model.options.module = name
            model.exportDirectory = directory
        }
    }
}
