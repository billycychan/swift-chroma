import Foundation
import Observation

@MainActor @Observable
final class PaletteLibrary {
    private struct LibraryFile: Codable {
        let version: Int
        let palettes: [SavedPalette]
    }

    private let url: URL
    private(set) var items: [SavedPalette] = []
    private(set) var loadError: String?

    init(directory: URL = .applicationSupportDirectory.appending(path: "Chroma")) {
        url = directory.appending(path: "Palettes.json")
    }

    func matching(_ query: String, favoritesOnly: Bool) -> [SavedPalette] {
        let terms = query.split(whereSeparator: \.isWhitespace).map(String.init)
        return items.filter { item in
            (!favoritesOnly || item.favorite) && terms.allSatisfy(item.matches)
        }
    }

    func read() {
        do {
            let data = try Data(contentsOf: url)
            let file = try JSONDecoder().decode(LibraryFile.self, from: data)
            guard (1...3).contains(file.version), Set(file.palettes.map(\.id)).count == file.palettes.count,
                file.palettes.allSatisfy({ entry in
                    entry.isValid && !entry.name.isEmpty && (entry.project == nil || file.version == 3)
                        && (!entry.hasTheme || file.version >= 2)
                })
            else { throw CocoaError(.fileReadCorruptFile) }
            items = file.palettes
            loadError = nil
        } catch CocoaError.fileReadNoSuchFile {
            items = []
            loadError = nil
        } catch {
            loadError =
                "Cannot read \(url.path). The original file is protected. \(error.localizedDescription)"
        }
    }

    func save(_ entry: SavedPalette) throws {
        var copy = entry
        copy.name = copy.name.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.collection = copy.collection.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !copy.name.isEmpty, copy.isValid else { throw CocoaError(.fileWriteInvalidFileName) }
        var result = items
        if let index = items.firstIndex(where: { $0.id == copy.id }) {
            result[index] = copy
        } else {
            result.insert(copy, at: 0)
        }
        try write(result)
    }

    func remove(_ entry: SavedPalette) throws {
        try write(items.filter { $0.id != entry.id })
    }

    private func write(_ entries: [SavedPalette]) throws {
        guard loadError == nil else { throw CocoaError(.fileReadCorruptFile) }
        // A v1 reader would strip appearance data the next time it wrote the file.
        let version =
            entries.contains { $0.project != nil } ? 3 : (entries.contains(where: \.hasTheme) ? 2 : 1)
        let data = try JSONEncoder().encode(LibraryFile(version: version, palettes: entries))
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: url, options: .atomic)
        items = entries
    }
}
