/// Representative colors from sampled pixels. Only the last supplemental shades are synthesized.
public struct ExtractedPalette: Equatable, Sendable {
    public let palette: Palette
    public let sampledCount: Int

    private struct Cluster {
        var red = 0
        var green = 0
        var blue = 0
        var count = 0

        mutating func add(_ color: RGB) {
            red += Int(color.red)
            green += Int(color.green)
            blue += Int(color.blue)
            count += 1
        }

        var average: RGB {
            RGB(red: UInt8(red / count), green: UInt8(green / count), blue: UInt8(blue / count))
        }
    }

    public init?(pixels: [RGB]) {
        // Coalesce neighboring bytes, then balance area against perceptual distance.
        var histogram: [Int: Cluster] = [:]
        for pixel in pixels {
            let key = (Int(pixel.red >> 4) << 8) | (Int(pixel.green >> 4) << 4) | Int(pixel.blue >> 4)
            histogram[key, default: Cluster()].add(pixel)
        }
        guard !histogram.isEmpty else { return nil }
        let clusters = histogram.sorted { $0.key < $1.key }.map(\.value)
        let coordinates = clusters.map { OKLab(LinearSRGB($0.average)) }
        var nearest = Array(repeating: Double.infinity, count: clusters.count)
        var colors: [RGB] = []
        while colors.count < 5 {
            var winner: Int?
            var best = 0.0
            for i in clusters.indices {
                let distance = nearest[i]
                if distance < 0.04 * 0.04 { continue }
                let score = Double(clusters[i].count) * min(distance, 1)
                if score > best {
                    best = score
                    winner = i
                }
            }
            guard let winner else { break }
            colors.append(clusters[winner].average)
            let chosen = coordinates[winner]
            for i in clusters.indices {
                let l = coordinates[i].lightness - chosen.lightness
                let a = coordinates[i].a - chosen.a
                let b = coordinates[i].b - chosen.b
                nearest[i] = min(nearest[i], l * l + a * a + b * b)
            }
        }

        guard let dominant = colors.first else { return nil }
        sampledCount = colors.count
        if sampledCount < 5 {
            for shade in PerceptualScale(dominant).colors where !colors.contains(shade) {
                colors.append(shade)
                if colors.count == 5 { break }
            }
        }
        guard let palette = Palette(colors: colors) else { return nil }
        self.palette = palette
    }
}
