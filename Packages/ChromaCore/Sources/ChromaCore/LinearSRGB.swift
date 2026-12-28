import Foundation

/// Unclipped linear channels. Values outside the display gamut must survive conversion.
struct LinearSRGB {
    let red: Double
    let green: Double
    let blue: Double

    init(_ color: RGB) {
        self.init(
            sRGBRed: Double(color.red) / 255, green: Double(color.green) / 255, blue: Double(color.blue) / 255
        )
    }

    init(sRGBRed red: Double, green: Double, blue: Double) {
        func decode(_ value: Double) -> Double {
            return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        self.red = decode(red)
        self.green = decode(green)
        self.blue = decode(blue)
    }

    // Inverse of the D65 transform in OKLab.
    init(_ lab: OKLab) {
        func cube(_ x: Double) -> Double { x * x * x }
        let l = cube(lab.lightness + 0.3963377774 * lab.a + 0.2158037573 * lab.b)
        let m = cube(lab.lightness - 0.1055613458 * lab.a - 0.0638541728 * lab.b)
        let s = cube(lab.lightness - 0.0894841775 * lab.a - 1.2914855480 * lab.b)

        red = 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s
        green = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s
        blue = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
    }

    var isInGamut: Bool {
        // Allow matrix round-off at sRGB primaries before the final byte conversion.
        let bounds = -0.000001...1.000001
        return bounds.contains(red) && bounds.contains(green) && bounds.contains(blue)
    }

    var encoded: RGB {
        precondition(isInGamut)
        func encode(_ value: Double) -> UInt8 {
            let x = min(1, max(0, value))
            let channel = x <= 0.0031308 ? 12.92 * x : 1.055 * pow(x, 1 / 2.4) - 0.055
            return UInt8((channel * 255).rounded())
        }
        return RGB(red: encode(red), green: encode(green), blue: encode(blue))
    }
}
