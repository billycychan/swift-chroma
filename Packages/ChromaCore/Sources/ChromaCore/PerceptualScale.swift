/// Five sRGB shades ordered by OKLCH lightness, including the exact source bytes.
public struct PerceptualScale: Equatable, Sendable {
    public let colors: [RGB]
    public let sourceIndex: Int

    private static let step = 0.15

    public init(_ source: RGB) {
        let base = OKLCH(source)
        let anchor = Self.anchor(for: base.lightness)
        sourceIndex = anchor
        colors = (0..<5).map { index in
            if index == anchor { return source }
            let target = base.lightness + Double(index - anchor) * Self.step
            return base.mappedToSRGB(at: target).linearRGB.encoded
        }
    }

    // Shift only when the centered range would extend past black or white.
    static func anchor(for lightness: Double) -> Int {
        if lightness < step { return 0 }
        if lightness < 2 * step { return 1 }
        if lightness > 1 - step { return 4 }
        if lightness > 1 - 2 * step { return 3 }
        return 2
    }
}
