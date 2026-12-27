public enum Harmony: String, Codable, CaseIterable, Sendable {
    case monochromatic, analogous, complementary, triadic

    fileprivate var offsets: [Double] {
        switch self {
        case .monochromatic: [0, 0, 0, 0, 0]
        case .analogous: [-48, -24, 0, 24, 48]
        case .complementary: [0, 180, 0, 180, 0]
        case .triadic: [-120, 120, 0, -120, 120]
        }
    }
}

public struct PaletteIntent: Equatable, Sendable {
    public let base: HSL
    public let harmony: Harmony
    public let direction: CreativeDirection

    public init(base: HSL, harmony: Harmony, direction: CreativeDirection = .essential) {
        self.base = base
        self.harmony = harmony
        self.direction = direction
    }
}

public struct Palette: Equatable, Sendable {
    public let colors: [RGB]

    public init(intent: PaletteIntent) {
        let steps = [-0.52, -0.26, 0, 0.34, 0.68]
        colors = zip(intent.harmony.offsets, steps).map { offset, step in
            intent.base.shifted(hue: offset, lightness: step).rgb
        }
    }

    /// Edited, imported and saved palettes have the same five positions as generated palettes.
    public init?(colors: [RGB]) {
        guard colors.count == 5 else { return nil }
        self.colors = colors
    }

    private init(sample: [RGB]) {
        colors = sample
    }

    public static let sample = Palette(sample: [
        RGB(red: 25, green: 56, blue: 89),
        RGB(red: 39, green: 125, blue: 135),
        RGB(red: 134, green: 197, blue: 178),
        RGB(red: 249, green: 206, blue: 130),
        RGB(red: 231, green: 117, blue: 86),
    ])
}

/// Advances through a repeatable 360-step cycle independently of prompt results.
public struct ManualPaletteSequence: Sendable {
    private var step = 0

    public init() {}

    public mutating func next(
        after previous: Palette, base selected: RGB? = nil, harmony override: Harmony? = nil
    ) -> Palette {
        if let selected, let override {
            return Palette(intent: PaletteIntent(base: HSL(selected), harmony: override))
        }
        // The hue step is coprime to 360. Two consecutive base colors always differ.
        for _ in 0..<2 {
            let hue = (195 + 137 * step) % 360
            let harmony = Harmony.allCases[(step + 1) % Harmony.allCases.count]
            step = (step + 1) % 360
            guard let base = HSL(hue: Double(hue), saturation: 0.62, lightness: 0.49) else {
                preconditionFailure("Invalid manual palette constants")
            }
            let next = Palette(
                intent: PaletteIntent(base: selected.map(HSL.init) ?? base, harmony: override ?? harmony))
            // A fixed neutral base can produce identical colors under every harmony.
            if selected != nil { return next }
            if next != previous { return next }
        }
        preconditionFailure("Consecutive manual palettes must differ")
    }
}
