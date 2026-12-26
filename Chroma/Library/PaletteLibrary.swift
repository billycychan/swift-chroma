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

    func read() {
        do {
            let data = try Data(contentsOf: url)
            let file = try JSONDecoder().decode(LibraryFile.self, from: data)
            guard (1...2).contains(file.version), Set(file.palettes.map(\.id)).count == file.palettes.count,
                file.palettes.allSatisfy({ $0.isValid && !$0.name.isEmpty })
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
        let version = entries.contains(where: \.hasTheme) ? 2 : 1
        let data = try JSONEncoder().encode(LibraryFile(version: version, palettes: entries))
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: url, options: .atomic)
        items = entries
    }
}
