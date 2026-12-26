import ChromaCore
import Foundation

/// Read the source catalog in place. Do not copy, follow symbolic links or write to the source.
enum CatalogReader {
    private enum Failure: String, LocalizedError {
        case invalid = "Choose a local .xcassets folder."
        case duplicatePath = "This catalog contains ambiguous color set paths."
        case tooLarge = "This catalog is too large to review. Choose a smaller catalog."
        case inaccessible = "Couldn’t read this color set."
        case unsupported = "Only universal colors without device or gamut restrictions are supported."
        case appearance = "Unrecognized or conflicting appearance variants."
        case space = "Requires opaque sRGB. Wide gamut and named colors need manual review."
        case transparent = "Transparent colors need manual review."
        case invalidComponents = "Incomplete or out-of-range color components."

        var errorDescription: String? { rawValue }
    }

    @concurrent
    static func read(_ url: URL) async throws -> [CatalogAsset] {
        guard url.isFileURL, url.pathExtension.lowercased() == "xcassets" else { throw Failure.invalid }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        let keys: Set<URLResourceKey> = [.isDirectoryKey, .isSymbolicLinkKey]
        let root = try url.resourceValues(forKeys: keys)
        guard root.isDirectory == true, root.isSymbolicLink == false else { throw Failure.invalid }

        var groups: [(URL, String)] = [(url, "")]
        var assets: [CatalogAsset] = []
        var names = Set<String>()
        var remaining = 50_000
        var remainingBytes = 32 * 1024 * 1024
        let otherAssets: Set<String> = [
            "appiconset", "imageset", "symbolset", "dataset", "launchimage", "xcassets",
        ]
        while let (folder, prefix) = groups.popLast() {
            try Task.checkCancellation()
            let children = try FileManager.default.contentsOfDirectory(
                at: folder, includingPropertiesForKeys: Array(keys), options: .skipsHiddenFiles)
            remaining -= children.count
            guard remaining >= 0 else { throw Failure.tooLarge }
            for child in children {
                try Task.checkCancellation()
                let values = try child.resourceValues(forKeys: keys)
                let directory = values.isDirectory == true && values.isSymbolicLink == false
                let suffix = child.pathExtension.lowercased()
                if suffix == "colorset" {
                    let name = prefix + child.deletingPathExtension().lastPathComponent
                    guard names.insert(name).inserted else { throw Failure.duplicatePath }
                    do {
                        guard directory else { throw Failure.inaccessible }
                        let variants = try decode(
                            child.appending(path: "Contents.json"), remaining: &remainingBytes)
                        assets.append(CatalogAsset(id: name, variants: variants, issue: nil))
                    } catch Failure.tooLarge { throw Failure.tooLarge } catch {
                        let issue = (error as? Failure) ?? .inaccessible
                        assets.append(CatalogAsset(id: name, variants: [:], issue: issue.rawValue))
                    }
                } else if directory && !otherAssets.contains(suffix) {
                    groups.append((child, prefix + child.lastPathComponent + "/"))
                }
            }
        }
        return assets.sorted { $0.id < $1.id }
    }

    private typealias Object = [String: Any]

    private static func decode(_ url: URL, remaining: inout Int) throws -> [Appearance: TokenValue] {
        let values = try url.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
        guard values.isRegularFile == true, values.isSymbolicLink == false else { throw Failure.inaccessible }
        let file = try FileHandle(forReadingFrom: url)
        defer { try? file.close() }
        let limit = 1_048_576
        guard let data = try file.read(upToCount: limit + 1) else { throw Failure.inaccessible }
        remaining -= data.count
        guard remaining >= 0 else { throw Failure.tooLarge }
        guard data.count <= limit,
            let fileContents = try JSONSerialization.jsonObject(with: data) as? Object,
            let entries = fileContents["colors"] as? [Object], !entries.isEmpty
        else { throw Failure.inaccessible }
        var result: [Appearance: TokenValue] = [:]
        for entry in entries {
            guard entry["idiom"] as? String == "universal",
                entry.keys.allSatisfy({ ["idiom", "appearances", "color"].contains($0) })
            else { throw Failure.unsupported }
            let appearance = try slot(entry["appearances"])
            guard result[appearance] == nil else { throw Failure.appearance }
            guard let color = entry["color"] as? Object,
                color["color-space"] as? String == "srgb",
                let components = color["components"] as? Object
            else { throw Failure.space }
            if let alpha = components["alpha"], try channel(alpha) != 1 { throw Failure.transparent }
            func byte(_ key: String) throws -> UInt8 {
                UInt8((try channel(components[key]) * 255).rounded())
            }
            result[appearance] = .color(try RGB(red: byte("red"), green: byte("green"), blue: byte("blue")))
        }

        // A mixed Chroma export may have a fallback Any solely for asset compilation.
        // The package resolves the marked slots through native APIs at runtime.
        let properties = fileContents["properties"] as? Object
        let userInfo = properties?["userInfo"] as? Object
        if let marker = userInfo?["ChromaSystemAppearances"] {
            guard let names = marker as? String else { throw Failure.appearance }
            var slots = Set<Appearance>()
            for key in names.components(separatedBy: ",") {
                guard let appearance = Appearance(rawValue: key), slots.insert(appearance).inserted,
                    appearance == .light || result[appearance] == nil
                else { throw Failure.appearance }
                result[appearance] = .system
            }
            guard result.count == Appearance.allCases.count, slots.count < result.count else {
                throw Failure.appearance
            }
        }
        return result
    }

    private static func slot(_ tags: Any?) throws -> Appearance {
        guard let tags else { return .light }
        guard let traits = tags as? [[String: String]] else { throw Failure.appearance }
        var dark = false
        var high = false
        var seen = Set<String>()
        for trait in traits {
            guard let name = trait["appearance"], seen.insert(name).inserted else { throw Failure.appearance }
            switch (name, trait["value"]) {
            case ("luminosity", "light"): break
            case ("luminosity", "dark"): dark = true
            case ("contrast", "high"): high = true
            default: throw Failure.appearance
            }
        }
        if dark { return high ? .darkHigh : .dark }
        return high ? .lightHigh : .light
    }

    private static func channel(_ raw: Any?) throws -> Double {
        let value: Double?
        if let text = raw as? String {
            if text.lowercased().hasPrefix("0x") {
                let digits = text.dropFirst(2)
                guard digits.count == 2, digits.allSatisfy(\.isHexDigit), let byte = UInt8(digits, radix: 16)
                else { throw Failure.invalidComponents }
                return Double(byte) / 255
            }
            value = Double(text)
        } else if let number = raw as? NSNumber, CFGetTypeID(number) != CFBooleanGetTypeID() {
            value = number.doubleValue
        } else {
            throw Failure.invalidComponents
        }
        guard let value, (0...1).contains(value) else { throw Failure.invalidComponents }
        return value
    }
}
