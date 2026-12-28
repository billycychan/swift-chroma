import Foundation
import Observation

@MainActor @Observable
final class PackageBookmarks {
    struct Entry: Identifiable, Codable {
        let id: UUID
        let name: String
        let path: String
        let bookmark: Data
        let swiftFile: SwiftFileRecord?
    }

    final class Access {
        let folder: URL

        init(_ folder: URL) throws {
            guard folder.startAccessingSecurityScopedResource() else {
                throw CocoaError(.fileReadNoPermission)
            }
            self.folder = folder
        }

        deinit { folder.stopAccessingSecurityScopedResource() }
    }

    private let key = "studio.packageBookmarks"
    private let defaults: UserDefaults?
    private(set) var entries: [Entry] {
        didSet {
            if entries.isEmpty {
                defaults?.removeObject(forKey: key)
            } else {
                defaults?.set(try? PropertyListEncoder().encode(entries), forKey: key)
            }
        }
    }

    init(defaults: UserDefaults?) {
        self.defaults = defaults
        entries =
            defaults?.data(forKey: key).flatMap {
                try? PropertyListDecoder().decode([Entry].self, from: $0)
            } ?? []
    }

    var packages: [Entry] { entries.filter { $0.swiftFile == nil } }
    var files: [SwiftFileLocation] {
        entries.compactMap { entry in
            guard let record = entry.swiftFile else { return nil }
            return SwiftFileLocation(url: URL(filePath: entry.path), record: record, bookmark: entry)
        }
    }

    func remember(_ folder: URL, replacing id: UUID? = nil, swiftFile: SwiftFileRecord? = nil) throws -> UUID
    {
        let data = try folder.bookmarkData(
            options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
        let id = id ?? entries.first { $0.path == folder.path }?.id ?? UUID()
        let entry = Entry(
            id: id, name: folder.lastPathComponent, path: folder.path, bookmark: data, swiftFile: swiftFile)
        entries = [entry] + entries.filter { $0.id != id }
        return id
    }

    func open(_ entry: Entry) throws -> Access {
        var stale = false
        let folder = try URL(
            resolvingBookmarkData: entry.bookmark,
            options: [.withSecurityScope, .withoutUI, .withoutMounting], relativeTo: nil,
            bookmarkDataIsStale: &stale)
        guard folder.lastPathComponent == entry.name else { throw CocoaError(.fileReadNoSuchFile) }
        let access = try Access(folder)
        if stale || folder.path != entry.path {
            _ = try remember(folder, replacing: entry.id, swiftFile: entry.swiftFile)
        }
        return access
    }

    func forget(_ id: UUID) { entries.removeAll { $0.id == id } }
}
