import ChromaCore
import Foundation
import ImageIO

enum ImageSampler {
    enum Failure: LocalizedError {
        case unreadable, transparent

        var errorDescription: String? {
            switch self {
            case .unreadable: "Couldn’t read the image. Try a PNG, JPEG or HEIC file."
            case .transparent: "No visible colors found. Try an image with more opaque pixels."
            }
        }
    }

    @concurrent
    static func read(_ url: URL) async throws -> ExtractedPalette {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        try Task.checkCancellation()
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 160,
            kCGImageSourceShouldCacheImmediately: true,
        ]
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
            let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
        else { throw Failure.unreadable }
        try Task.checkCancellation()
        let pixels = try sample(image)
        guard let result = ExtractedPalette(pixels: pixels) else { throw Failure.transparent }
        return result
    }

    static func sample(_ image: CGImage) throws -> [RGB] {
        let width = image.width
        let height = image.height
        guard width > 0, height > 0, width <= 160, height <= 160,
            let space = CGColorSpace(name: CGColorSpace.sRGB),
            let context = CGContext(
                data: nil, width: width, height: height,
                bitsPerComponent: 8, bytesPerRow: width * 4, space: space,
                bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue
            ),
            let data = context.data
        else { throw Failure.unreadable }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        return withExtendedLifetime(context) {
            let bytes = data.assumingMemoryBound(to: UInt8.self)
            var pixels: [RGB] = []
            pixels.reserveCapacity(width * height)
            for i in stride(from: 0, to: width * height * 4, by: 4) {
                let alpha = Int(bytes[i + 3])
                guard alpha >= 128 else { continue }
                func channel(_ offset: Int) -> UInt8 {
                    UInt8(clamping: (Int(bytes[i + offset]) * 255 + alpha / 2) / alpha)
                }
                pixels.append(RGB(red: channel(0), green: channel(1), blue: channel(2)))
            }
            return pixels
        }
    }
}
