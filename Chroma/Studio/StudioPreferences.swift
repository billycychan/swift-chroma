import ChromaCore
import SwiftUI

enum StudioScheme: String, CaseIterable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"

    var scheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

enum LibraryOrder: String, CaseIterable {
    case newest = "Newest first"
    case name = "Name"
    case favorites = "Favorites first"

    func arranged(_ snapshots: [SavedPalette]) -> [SavedPalette] {
        switch self {
        case .newest: snapshots
        case .name: snapshots.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        case .favorites: snapshots.sorted { $0.favorite && !$1.favorite }
        }
    }
}

enum GallerySpacing: String, CaseIterable {
    case standard = "Standard"
    case spacious = "Spacious"

    // Keep the original minimum card width, or reserve an extra 80 points for long labels.
    func columns(in width: CGFloat) -> Int {
        max(1, Int(width / (self == .standard ? 260 : 340)))
    }
}

/// Read once when creating the studio. Changing these defaults must never interrupt inspection.
struct PreviewDefaults: DynamicProperty {
    @AppStorage var canvas: StudioCanvas
    @AppStorage var desktop: Bool
    @AppStorage var screen: SummitScreen
    @AppStorage var dark: Bool
    @AppStorage var compare: Bool
    @AppStorage var high: Bool

    init(store: UserDefaults? = nil) {
        _canvas = AppStorage(wrappedValue: StudioCanvas.summit, "preview.canvas", store: store)
        _desktop = AppStorage(wrappedValue: false, "preview.desktop", store: store)
        _screen = AppStorage(wrappedValue: SummitScreen.detail, "preview.screen", store: store)
        _dark = AppStorage(wrappedValue: false, "preview.dark", store: store)
        _compare = AppStorage(wrappedValue: false, "preview.compare", store: store)
        _high = AppStorage(wrappedValue: false, "preview.high", store: store)
    }

    @MainActor func apply(to model: StudioModel) {
        model.canvas = canvas
        model.desktop = desktop
        model.screen = screen
        model.darkPreview = dark
        model.comparing = compare
        model.increasedContrast = high
    }

    var isDefault: Bool {
        canvas == .summit && !desktop && screen == .detail && !dark && !compare && !high
    }

    func reset() {
        canvas = .summit
        desktop = false
        screen = .detail
        dark = false
        compare = false
        high = false
    }
}

struct CopyPreferences: DynamicProperty {
    @AppStorage var format: CopyFormat
    @AppStorage var lowercase: Bool

    init(store: UserDefaults? = nil) {
        _format = AppStorage(wrappedValue: CopyFormat.hex, "copy.format", store: store)
        _lowercase = AppStorage(wrappedValue: false, "copy.lowercase", store: store)
    }

    func value(_ color: RGB, as override: CopyFormat? = nil) -> String {
        let selected = override ?? format
        let text = selected.value(color)
        return selected == .hex && lowercase ? text.lowercased() : text
    }
}

struct SnippetDefaults: DynamicProperty {
    @AppStorage var scope: ExportScope
    @AppStorage var format: PaletteExport.Format
    @AppStorage private var storedPrefix: String

    init(store: UserDefaults? = nil) {
        _scope = AppStorage(wrappedValue: ExportScope.theme, "snippet.scope", store: store)
        _format = AppStorage(wrappedValue: PaletteExport.Format.swift, "snippet.format", store: store)
        _storedPrefix = AppStorage(wrappedValue: "Chroma", "snippet.prefix", store: store)
    }

    var prefix: String {
        get { PaletteExport.validPrefix(storedPrefix) ? storedPrefix : "Chroma" }
        nonmutating set {
            if PaletteExport.validPrefix(newValue) { storedPrefix = newValue }
        }
    }

    var isDefault: Bool { scope == .theme && format == .swift && storedPrefix == "Chroma" }

    func reset() {
        scope = .theme
        format = .swift
        prefix = "Chroma"
    }
}
