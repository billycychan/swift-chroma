import ChromaCore
import CryptoKit
import Foundation

private struct Ownership: Codable, Equatable {
    static let filename = "ChromaManifest.json"
    let version: Int
    let module: String
    let tokens: [String]
    let files: [String: String]

    init(name: String, files: [String: Data]) {
        version = 1
        module = name
        tokens = Token.allCases.map(\.rawValue)
        self.files = files.mapValues(Self.digest)
    }

    static func digest(_ data: Data) -> String {
        Data(SHA256.hash(data: data)).base64EncodedString()
    }
}

enum PackageConflict: LocalizedError {
    case changed(String)
    case occupied(String)
    case nested(String)
    case recovery(URL)
    case outdated

    var errorDescription: String? {
        switch self {
        case .outdated:
            "The package changed during review. Review the latest version before updating."
        case .changed(let path):
            "Export stopped because \(path) was edited, removed or isn't owned by Chroma. Restore it or export to another folder."
        case .occupied(let name):
            "\(name) already exists without a Chroma manifest. Choose another folder or change the package name."
        case .nested(let name):
            "This is already a Chroma package. Use \(name) as the package name to update it, or choose another folder."
        case .recovery(let directory):
            "Couldn’t restore every file. Your originals remain in \(directory.path)."
        }
    }
}

extension DesignPackage {
    enum WriteResult: Sendable, Equatable {
        case created, unchanged, updated
        case needsConfirmation(PackageReview)
    }

    /// A picker can point to either the parent or the existing generated package.
    /// Only a fresh selection can create a package. Updates always recheck ownership.
    @concurrent
    func export(to selection: URL, fromPicker: Bool, confirming review: PackageReview? = nil) async throws
        -> (directory: URL, result: WriteResult)
    {
        guard isValid else { throw CocoaError(.fileWriteInvalidFileName) }
        let selectedPackage = fromPicker && selection.lastPathComponent == name
        let directory = selectedPackage ? selection.deletingLastPathComponent() : selection
        if let review {
            return (directory, try regenerate(in: directory, confirming: review))
        }
        guard fromPicker else {
            return (directory, try regenerate(in: directory, previewOnly: true))
        }
        if !selectedPackage, try fileType(selection.appending(path: Ownership.filename)) != nil {
            throw PackageConflict.nested(selection.lastPathComponent)
        }
        let root = directory.appending(path: name, directoryHint: .isDirectory)
        if !selectedPackage, try fileType(root) == nil {
            try create(in: directory)
            return (directory, .created)
        }
        return (directory, try regenerate(in: directory, previewOnly: true))
    }

    func files() throws -> [String: Data] {
        var result = try generatedFiles()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted, .withoutEscapingSlashes]
        result[Ownership.filename] = try encoder.encode(Ownership(name: name, files: result))
        return result
    }

    @discardableResult
    func create(in directory: URL) throws -> URL {
        let output = try files()
        let manager = FileManager.default
        let stage = directory.appending(path: ".chroma-\(UUID())", directoryHint: .isDirectory)
        let destination = directory.appending(path: name, directoryHint: .isDirectory)
        try manager.createDirectory(at: stage, withIntermediateDirectories: false)
        defer { try? manager.removeItem(at: stage) }
        for (path, bytes) in output {
            let url = stage.appending(path: path)
            try manager.createDirectory(
                at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try bytes.write(to: url, options: .withoutOverwriting)
        }
        try manager.moveItem(at: stage, to: destination)
        return destination
    }

    func regenerate(
        in directory: URL, previewOnly: Bool = false, confirming review: PackageReview? = nil,
        installFile: (URL, URL) throws -> Void = FileManager.default.moveItem(at:to:)
    ) throws -> WriteResult {
        let output = try files()
        let root = directory.appending(path: name, directoryHint: .isDirectory)
        guard try fileType(root) == .typeDirectory else {
            throw previewOnly ? PackageConflict.occupied(name) : PackageConflict.changed(name)
        }
        let manifest = root.appending(path: Ownership.filename)
        guard try fileType(manifest) == .typeRegular else {
            throw previewOnly ? PackageConflict.occupied(name) : PackageConflict.changed(Ownership.filename)
        }
        let bytes = try Data(contentsOf: manifest)
        if let review {
            guard review.folder == root, review.revision == Ownership.digest(bytes),
                review.proposed == output[Ownership.filename].map(Ownership.digest)
            else {
                throw PackageConflict.outdated
            }
        }
        guard let previous = try? JSONDecoder().decode(Ownership.self, from: bytes),
            previous.version == 1, previous.module == name,
            previous.tokens == Token.allCases.map(\.rawValue),
            previous.files["Package.swift"] != nil
        else { throw PackageConflict.changed(Ownership.filename) }

        // Only accept paths derived from our schema. Even a malicious manifest
        // cannot authorize traversal or claim a developer's own Swift files.
        var allowed = Set(output.keys)
        allowed.remove(Ownership.filename)
        for token in Token.allCases {
            let group = "Sources/\(name)/Resources/Colors.xcassets/\(token.group.capitalized)"
            allowed.insert("\(group)/Contents.json")
            allowed.insert("\(group)/\(assetName(token)).colorset/Contents.json")
        }
        guard Set(previous.files.keys).isSubset(of: allowed) else {
            throw PackageConflict.changed(Ownership.filename)
        }

        var old = previous.files
        old[Ownership.filename] = Ownership.digest(bytes)
        let paths = Set(output.keys).union(old.keys).sorted()
        for path in paths {
            try validate(path, under: root, expected: old[path])
        }
        let changed = paths.filter { path in
            path != Ownership.filename && output[path].map(Ownership.digest) != old[path]
        }
        guard !changed.isEmpty || bytes != output[Ownership.filename] else { return .unchanged }
        if previewOnly {
            guard let proposed = output[Ownership.filename] else { throw PackageConflict.outdated }
            let path = "Documentation/ColorUsage.md"
            let usage = try previous.files[path].map { expected in
                let data = try Data(contentsOf: root.appending(path: path))
                guard Ownership.digest(data) == expected else { throw PackageConflict.changed(path) }
                return data
            }
            return .needsConfirmation(
                PackageReview(
                    folder: root, proposed: Ownership.digest(proposed), revision: Ownership.digest(bytes),
                    paths: changed + [Ownership.filename], usage: usage,
                    system: system))
        }
        try install(
            changed + [Ownership.filename], under: root, old: old, output: output, installFile: installFile)
        return .updated
    }

    private func fileType(_ url: URL) throws -> FileAttributeType? {
        do {
            return try FileManager.default.attributesOfItem(atPath: url.path)[.type] as? FileAttributeType
        } catch CocoaError.fileReadNoSuchFile { return nil }
    }

    private func validate(_ path: String, under root: URL, expected: String?) throws {
        var parent = root
        for part in path.split(separator: "/").dropLast() {
            parent.append(path: String(part))
            if let type = try fileType(parent), type != .typeDirectory { throw PackageConflict.changed(path) }
        }
        let file = root.appending(path: path)
        let type = try fileType(file)
        if let expected {
            guard type == .typeRegular, try Ownership.digest(Data(contentsOf: file)) == expected else {
                throw PackageConflict.changed(path)
            }
        } else if type != nil {
            throw PackageConflict.changed(path)
        }
    }

    private func install(
        _ paths: [String], under root: URL, old: [String: String], output: [String: Data],
        installFile: (URL, URL) throws -> Void
    )
        throws
    {
        let manager = FileManager.default
        let stage = root.appending(path: ".chroma-\(UUID())", directoryHint: .isDirectory)
        let backup = stage.appending(path: "originals")
        let incoming = stage.appending(path: "incoming")
        try manager.createDirectory(at: stage, withIntermediateDirectories: false)
        var preserve = false
        defer { if !preserve { try? manager.removeItem(at: stage) } }
        for path in paths {
            if let data = output[path] {
                let url = incoming.appending(path: path)
                try manager.createDirectory(
                    at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
                try data.write(to: url, options: .withoutOverwriting)
            }
        }
        var moved: [String] = []
        var installed: [String] = []
        var created: [URL] = []
        do {
            for path in paths {
                try validate(path, under: root, expected: old[path])
                let url = root.appending(path: path)
                if old[path] != nil {
                    let original = backup.appending(path: path)
                    try manager.createDirectory(
                        at: original.deletingLastPathComponent(), withIntermediateDirectories: true)
                    try manager.moveItem(at: url, to: original)
                    moved.append(path)
                }
                if output[path] != nil {
                    var directory = root
                    for part in path.split(separator: "/").dropLast() {
                        directory.append(path: String(part))
                        if try fileType(directory) == nil {
                            try manager.createDirectory(at: directory, withIntermediateDirectories: false)
                            created.append(directory)
                        }
                    }
                    try installFile(incoming.appending(path: path), url)
                    installed.append(path)
                }
            }
        } catch {
            do {
                for path in installed.reversed() {
                    try validate(path, under: root, expected: output[path].map(Ownership.digest))
                    try manager.removeItem(at: root.appending(path: path))
                }
                for path in moved.reversed() {
                    try validate(path, under: root, expected: nil)
                    try manager.moveItem(at: backup.appending(path: path), to: root.appending(path: path))
                }
                for url in created.reversed() { removeEmpty(url) }
            } catch {
                preserve = true
                throw PackageConflict.recovery(stage)
            }
            throw error
        }
        for path in moved where output[path] == nil {
            let parent = root.appending(path: path).deletingLastPathComponent()
            removeEmpty(parent)
            if parent.pathExtension == "colorset" { removeEmpty(parent.deletingLastPathComponent()) }
        }
    }

    private func removeEmpty(_ directory: URL) {
        // rmdir only removes empty directories, including under concurrent writes.
        _ = directory.withUnsafeFileSystemRepresentation { pointer in
            guard let pointer else { return Int32(-1) }
            return rmdir(pointer)
        }
    }
}
