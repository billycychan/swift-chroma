import Foundation

/// HSL over encoded sRGB. Lightness is not perceptually uniform.
public struct HSL: Equatable, Sendable {
    public private(set) var hue: Double
    public let saturation: Double
    public private(set) var lightness: Double

    public init?(hue: Double, saturation: Double, lightness: Double) {
        guard hue.isFinite, (0...1).contains(saturation), (0...1).contains(lightness) else { return nil }
        self.hue = Self.degrees(hue)
        self.saturation = saturation
        self.lightness = lightness
    }

    private static func degrees(_ value: Double) -> Double {
        let remainder = value.truncatingRemainder(dividingBy: 360)
        let positive = remainder < 0 ? remainder + 360 : remainder
        return positive == 360 ? 0 : positive
    }

    public init(_ color: RGB) {
        let r = Double(color.red) / 255
        let g = Double(color.green) / 255
        let b = Double(color.blue) / 255
        let high = max(r, g, b)
        let low = min(r, g, b)
        let delta = high - low
        lightness = (high + low) / 2
        guard delta > 0 else {
            hue = 0
            saturation = 0
            return
        }
        saturation = min(1, delta / (1 - abs(2 * lightness - 1)))
        let sector: Double
        if high == r {
            sector = (g - b) / delta
        } else if high == g {
            sector = (b - r) / delta + 2
        } else {
            sector = (r - g) / delta + 4
        }
        hue = Self.degrees(60 * sector)
    }

    public var rgb: RGB {
        let chroma = (1 - abs(2 * lightness - 1)) * saturation
        let sector = hue / 60
        let x = chroma * (1 - abs(sector.truncatingRemainder(dividingBy: 2) - 1))
        let offset = lightness - chroma / 2
        func byte(_ channel: Double) -> UInt8 {
            UInt8(clamping: Int(((channel + offset) * 255).rounded()))
        }
        let channels: (Double, Double, Double)
        switch Int(sector) {
        case 0: channels = (chroma, x, 0)
        case 1: channels = (x, chroma, 0)
        case 2: channels = (0, chroma, x)
        case 3: channels = (0, x, chroma)
        case 4: channels = (x, 0, chroma)
        default: channels = (chroma, 0, x)
        }
        return RGB(red: byte(channels.0), green: byte(channels.1), blue: byte(channels.2))
    }

    func shifted(hue offset: Double, lightness step: Double) -> HSL {
        var result = self
        // Scale toward black or white so even very dark or light bases retain variation.
        result.lightness = step < 0 ? lightness * (1 + step) : lightness + step * (1 - lightness)
        result.hue = Self.degrees(hue + offset)
        return result
    }
}

extension RGB {
    /// WCAG 2.2 relative luminance uses linear sRGB, not HSL lightness.
    public var relativeLuminance: Double {
        func linear(_ byte: UInt8) -> Double {
            let value = Double(byte) / 255
            return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }

    public func contrastRatio(with other: RGB) -> Double {
        let a = relativeLuminance
        let b = other.relativeLuminance
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }
}
