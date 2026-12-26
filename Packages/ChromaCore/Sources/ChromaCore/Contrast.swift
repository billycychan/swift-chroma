/// WCAG 2.2 text contrast for two opaque sRGB colors, evaluated before display rounding.
public struct TextContrast: Equatable, Sendable {
    public let ratio: Double
    public var normalAA: Bool { ratio >= 4.5 }
    public var largeAA: Bool { ratio >= 3 }
    public var normalAAA: Bool { ratio >= 7 }
    public var largeAAA: Bool { ratio >= 4.5 }

    public init(_ text: RGB, on background: RGB) {
        ratio = text.contrastRatio(with: background)
    }
}

extension RGB {
    public static let black = RGB(red: 0, green: 0, blue: 0)
    public static let white = RGB(red: 255, green: 255, blue: 255)

    public var contrastingInk: RGB {
        contrastRatio(with: .black) >= contrastRatio(with: .white) ? .black : .white
    }
}
