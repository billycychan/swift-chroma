/// Eleven light-to-dark sRGB tones. The closest nominal stop holds the exact seed.
public struct TonalScale: Equatable, Sendable {
    public static let levels = [50, 100, 200, 300, 400, 500, 600, 700, 800, 900, 950]
    private static let targets = [0.975, 0.93, 0.85, 0.77, 0.69, 0.61, 0.53, 0.45, 0.37, 0.29, 0.19]
    public let colors: [RGB]
    public let sourceIndex: Int

    public init(_ source: RGB) {
        let base = OKLCH(source)
        let targets = Self.targets
        let anchor =
            targets.indices.min {
                abs(targets[$0] - base.lightness) < abs(targets[$1] - base.lightness)
            } ?? 0
        sourceIndex = anchor
        colors = targets.indices.map { index in
            if index == anchor { return source }
            // Redistribute the gap introduced by snapping across the neighboring stops.
            let span = index < anchor ? anchor : targets.count - 1 - anchor
            let weight = 1 - Double(abs(index - anchor)) / Double(span)
            let level = targets[index] + (base.lightness - targets[anchor]) * weight
            return base.mappedToSRGB(at: level).linearRGB.encoded
        }
    }
}
