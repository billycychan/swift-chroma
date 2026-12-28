import ChromaCore
import ChromaIntelligence
import SwiftUI
import UniformTypeIdentifiers

struct StudioView: View {
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.undoManager) private var undoManager
    @AppStorage("studio.didFinishWelcome") private var didFinishWelcome = false
    @State private var revisiting = false
    @State private var library = PaletteLibrary()
    @State private var sheet: StudioSheet?
    @State private var importing = false
    @State private var catalog = false
    @State private var importError: String?
    @State private var model: StudioModel
    @State private var compact = false
    @State private var searchRequest = 0
    @State private var sidebar = Sidebar.colors
    @State private var savedSnapshot: UUID?

    private enum Sidebar {
        case colors, search, inspector
    }

    init(
        provider: any PaletteIntentProvider, darkPreview: Bool = false, startup: PreviewDefaults? = nil,
        packages: PackageBookmarks = PackageBookmarks(defaults: nil)
    ) {
        let studio = StudioModel(provider: provider, darkPreview: darkPreview, packages: packages)
        startup?.apply(to: studio)
        _model = State(initialValue: studio)
    }

    var body: some View {
        Group {
            if let welcome = WelcomeMode(completed: didFinishWelcome, revisiting: revisiting) {
                WelcomeView(mode: welcome, reduceMotion: reduceMotion, contrast: contrast) { proposal in
                    sheet = welcome.finish(proposal, in: model, increasedContrast: contrast == .increased)
                    didFinishWelcome = true
                    revisiting = false
                }
            } else {
                workspace
            }
        }
        .frame(minWidth: 680, minHeight: 430)
        .focusedSceneValue(\.showWelcome, canRevisit ? $revisiting : nil)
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
            case .welcomeReview(let proposal):
                DirectionReview(model: model, proposal: proposal)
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
                    if model.system == entry.system {
                        model.rename(name)
                        savedSnapshot = entry.id
                    }
                }
            case .export:
                ExportSheet(system: model.system)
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
    }

    private var canRevisit: Bool {
        didFinishWelcome && !revisiting && sheet == nil && !importing && !model.isGenerating
    }

    private var workspace: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                if !model.focusedCanvas {
                    sidebarContent
                        .frame(width: compact ? 292 : 316)
                        .background { StudioPanel() }
                    Divider()
                }
                PreviewPanel(model: model)
                if !compact && !model.focusedCanvas {
                    Divider()
                    TokenInspector(model: model).frame(width: 292).background { StudioPanel() }
                }
            }
            if !model.focusedCanvas {
                Divider()
                SourceStrip(
                    model: model, compact: compact, open: { sheet = .palette }, openBrand: { sheet = .brand })
            }
        }
        .background { StudioBackdrop() }
        .containerBackground(.clear, for: .window)
        .navigationSubtitle(savedSnapshot == nil ? model.title : "Snapshot saved · \(model.title)")
        .task(id: savedSnapshot) {
            guard savedSnapshot != nil else { return }
            do {
                try await Task.sleep(for: .seconds(2))
                savedSnapshot = nil
            } catch { return }
        }
        .onChange(of: model.system) { savedSnapshot = nil }
        .onGeometryChange(for: Bool.self) {
            $0.size.width < 1000
        } action: {
            compact = $0
            if !compact && sidebar == .inspector { sidebar = .colors }
        }
        .onChange(of: model.tokenRevealRequest) {
            sidebar = compact ? .inspector : .colors
        }
        .toolbar { actions }
    }

    @ViewBuilder private var sidebarContent: some View {
        VStack(spacing: 0) {
            if compact && sidebar != .search {
                Picker("Sidebar", selection: $sidebar) {
                    Text("Colors").tag(Sidebar.colors)
                    Text("Inspector").tag(Sidebar.inspector)
                }
                .labelsHidden().pickerStyle(.segmented).padding(.horizontal, 13).padding(.top, 10)
            }
            switch sidebar {
            case .search:
                TokenBrowser(model: model, searchRequest: searchRequest) {
                    sidebar = .colors
                }
            case .colors:
                TokenMap(model: model, find: findColor) {
                    if compact { sidebar = .inspector }
                }
            case .inspector:
                TokenInspector(model: model)
            }
        }
    }

    private func findColor() {
        model.focusedCanvas = false
        searchRequest += 1
        sidebar = .search
    }

    @ToolbarContentBuilder private var actions: some ToolbarContent {
        ToolbarItemGroup(placement: .navigation) {
            Button("Find Color", systemImage: "magnifyingglass", action: findColor)
                .keyboardShortcut("f").help("Find a color by name, use or hex")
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
                .keyboardShortcut("l").help("Open saved snapshots")
            Button("Save Snapshot", systemImage: "bookmark") {
                let entry = model.snapshot
                sheet = .save(entry)
            }.keyboardShortcut("s").help("Save a project snapshot to the library")
        }
        ToolbarSpacer(.fixed, placement: .primaryAction)
        ToolbarItemGroup(placement: .primaryAction) {
            Button("Contrast Assistant", systemImage: "checklist") {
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
        }
        ToolbarSpacer(.fixed, placement: .primaryAction)
        ToolbarItem(placement: .primaryAction) {
            PackageExportButton(model: model, compact: compact) { sheet = .export }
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
