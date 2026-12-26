import Foundation

extension DesignPackage {
    @discardableResult
    func create(in directory: URL) throws -> URL {
        let files = try files()
        let manager = FileManager.default
        let stage = directory.appending(path: ".chroma-\(UUID())", directoryHint: .isDirectory)
        let destination = directory.appending(path: name, directoryHint: .isDirectory)
        try manager.createDirectory(at: stage, withIntermediateDirectories: false)
        defer { try? manager.removeItem(at: stage) }
        for (path, bytes) in files {
            let url = stage.appending(path: path)
            try manager.createDirectory(
                at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try bytes.write(to: url, options: .withoutOverwriting)
        }
        try manager.moveItem(at: stage, to: destination)
        return destination
    }
}
