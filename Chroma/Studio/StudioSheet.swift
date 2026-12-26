import Foundation

enum StudioSheet: Identifiable {
    case package, palette, brand, contrast, library, export
    case save(SavedPalette)
    case image(URL)
    case catalog(URL)

    var id: String {
        switch self {
        case .package: "package"
        case .palette: "palette"
        case .brand: "brand"
        case .contrast: "contrast"
        case .library: "library"
        case .export: "export"
        case .save(let entry): entry.id.uuidString
        case .image(let url), .catalog(let url): url.absoluteString
        }
    }
}
