import Testing

@testable import ChromaCore

@Test(arguments: [
    (0.0, 0), (0.149999, 0), (0.15, 1), (0.299999, 1), (0.3, 2),
    (0.7, 2), (0.700001, 3), (0.85, 3), (0.850001, 4), (1.0, 4),
])
func keepsSourceAsCloseToCenterAsPossible(lightness: Double, index: Int) {
    #expect(PerceptualScale.anchor(for: lightness) == index)
}

@Test
func scaleRetainsExactSourceAndIncreasesInLightness() {
    let grays = (UInt8.min...UInt8.max).map { RGB(red: $0, green: $0, blue: $0) }
    let saturated = ["FF0000", "00FF00", "0000FF", "FFFF00", "00FFFF", "FF00FF"].compactMap(RGB.init(hex:))
    for source in grays + saturated + Palette.sample.colors {
        let scale = PerceptualScale(source)
        #expect(scale == PerceptualScale(source))
        #expect(scale.colors.count == 5)
        #expect(Set(scale.colors).count == 5)
        #expect(scale.colors[scale.sourceIndex] == source)
        var previous = -1.0
        for (index, color) in scale.colors.enumerated() {
            let lightness = OKLCH(color).lightness
            #expect(lightness > previous)
            previous = lightness
            let target = OKLCH(source).lightness + Double(index - scale.sourceIndex) * 0.15
            // Very dark colors can collapse to black after 8-bit quantization.
            #expect(abs(lightness - target) < 0.055)
            if source.red == source.green && source.green == source.blue {
                #expect(color.red == color.green && color.green == color.blue)
            }
        }
    }
}
