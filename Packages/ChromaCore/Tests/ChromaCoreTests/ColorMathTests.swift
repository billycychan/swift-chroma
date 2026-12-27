import ChromaCore
import Testing

@Test(arguments: [(-30.0, 330.0), (720, 0), (-360, 0), (384.5, 24.5)])
func wrapsHue(input: Double, expected: Double) {
    #expect(HSL(hue: input, saturation: 0.5, lightness: 1)?.hue == expected)
}

@Test(arguments: [Double.nan, .infinity, -.infinity, -0.01, 1.01])
func validatesRanges(_ invalid: Double) {
    #expect(HSL(hue: 0, saturation: invalid, lightness: 0) == nil)
    #expect(HSL(hue: 0, saturation: 1, lightness: invalid) == nil)
    if !invalid.isFinite {
        #expect(HSL(hue: invalid, saturation: 0, lightness: 1) == nil)
    }
}

@Test(arguments: [("FF0000", 0.0), ("00FF00", 120), ("0000FF", 240), ("FF00FF", 300)])
func primaryColors(hex: String, hue: Double) throws {
    let color = try #require(RGB(hex: hex))
    let hsl = try #require(HSL(hue: hue, saturation: 1, lightness: 0.5))
    #expect(HSL(color) == hsl)
    #expect(hsl.rgb == color)
}

@Test
func roundTripsAcrossSectors() {
    let values: [UInt8] = [0, 1, 10, 11, 42, 127, 128, 211, 254, 255]
    for red in values {
        for green in values {
            for blue in values {
                let color = RGB(red: red, green: green, blue: blue)
                let hsl = HSL(color)
                #expect(hsl.rgb == color)
                #expect(OKLCH(color).rgb == color)
                if red == green && green == blue {
                    #expect(hsl.hue == 0 && hsl.saturation == 0)
                }
            }
        }
    }
}

@Test
func wcagReferenceValues() throws {
    let black = try #require(RGB(hex: "000000"))
    let white = try #require(RGB(hex: "FFFFFF"))
    let gray = try #require(RGB(hex: "777777"))
    #expect(black.relativeLuminance == 0)
    #expect(abs(white.relativeLuminance - 1) < 1e-9)
    #expect(abs(black.contrastRatio(with: white) - 21) < 1e-9)
    #expect(gray.contrastRatio(with: gray) == 1)
    #expect(abs(gray.contrastRatio(with: white) - 4.48) < 0.01)
    #expect(gray.contrastRatio(with: white) == white.contrastRatio(with: gray))
}

@Test(arguments: Harmony.allCases)
func deterministicHarmonies(_ harmony: Harmony) throws {
    for lightness in [0.0, 0.45, 1.0] {
        let base = try #require(HSL(hue: 355, saturation: 0.7, lightness: lightness))
        let intent = PaletteIntent(base: base, harmony: harmony)
        let palette = Palette(intent: intent)
        #expect(palette.colors.count == 5)
        #expect(palette.colors[2] == base.rgb)
        #expect(palette == Palette(intent: intent))
        #expect(palette.colors.first != palette.colors.last)
    }
}

@Test
func skipsTheCurrentPaletteWhenResumingManualGeneration() {
    var sequence = ManualPaletteSequence()
    var other = sequence
    let first = sequence.next(after: .sample)
    let second = sequence.next(after: first)
    #expect(first != second)
    #expect(other.next(after: first) == second)
}

@Test
func preservesM0TriadicPalette() throws {
    let red = try #require(HSL(hue: 0, saturation: 1, lightness: 0.5))
    let palette = Palette(intent: PaletteIntent(base: red, harmony: .triadic))
    #expect(palette.colors.map(\.hex) == ["#00007A", "#00BD00", "#FF0000", "#5757FF", "#ADFFAD"])
}

@Test func manualConstraintsAllowNeutralRepeatsAndPreserveUnconstrainedSequence() {
    var sequence = ManualPaletteSequence()
    var control = sequence
    let fixed = sequence.next(after: .sample, base: .white, harmony: .triadic)
    #expect(sequence.next(after: .sample) == control.next(after: .sample))
    #expect(sequence.next(after: fixed, base: .white) == fixed)
    let generated = sequence.next(after: .sample, harmony: .monochromatic)
    #expect(generated.colors.allSatisfy { abs(HSL($0).hue - HSL(generated.colors[2]).hue) < 2 })
}
