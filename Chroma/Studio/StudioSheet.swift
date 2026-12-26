import Foundation

enum StudioSheet: Identifiable {
    case package, edit, contrast, library, export, preview
    case save(SavedPalette)
    case image(URL)

    var id: String {
        switch self {
        case .package: "package"
        case .edit: "edit"
        case .contrast: "contrast"
        case .library: "library"
        case .export: "export"
        case .preview: "preview"
        case .save(let entry): entry.id.uuidString
        case .image(let url): url.absoluteString
        }
    }
}
