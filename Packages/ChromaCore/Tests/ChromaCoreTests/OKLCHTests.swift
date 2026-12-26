import Testing

@testable import ChromaCore

// D65 reference coordinates, rounded to eight decimal places. A round trip alone
// could hide matching errors in both directions of the transformation.
@Test(arguments: [
    ("000000", 0.0, 0.0, 0.0),
    ("FFFFFF", 1.0, 0.0, 0.0),
    ("FF0000", 0.62795536, 0.22486306, 0.12584630),
    ("00FF00", 0.86643961, -0.23388757, 0.17949848),
    ("0000FF", 0.45201372, -0.03245698, -0.31152815),
    ("FFFF00", 0.96798272, -0.07136908, 0.19856975),
    ("00FFFF", 0.90539923, -0.14944394, -0.03939816),
    ("FF00FF", 0.70167386, 0.27456629, -0.16915606),
])
func matchesOKLabCoordinates(hex: String, lightness: Double, a: Double, b: Double) throws {
    let rgb = try #require(RGB(hex: hex))
    let lab = OKLab(OKLCH(rgb))
    #expect(abs(lab.lightness - lightness) < 1e-6)
    #expect(abs(lab.a - a) < 1e-6)
    #expect(abs(lab.b - b) < 1e-6)
}

@Test
func grayHasNoHue() {
    for byte in UInt8.min...UInt8.max {
        let rgb = RGB(red: byte, green: byte, blue: byte)
        let color = OKLCH(rgb)
        #expect(color.chroma == 0)
        #expect(color.hue == nil)
        #expect(color.rgb == rgb)
    }
}

@Test
func validatesPolarComponents() {
    #expect(OKLCH(lightness: 0.5, chroma: 0.1, hue: -30)?.hue == 330)
    #expect(OKLCH(lightness: 0.5, chroma: 0.1, hue: 720)?.hue == 0)
    #expect(OKLCH(lightness: 0.5, chroma: 0.000004, hue: 38) == OKLCH(lightness: 0.5, chroma: 0, hue: nil))
    #expect(OKLCH(lightness: 0.5, chroma: 0.000005, hue: 38)?.hue == 38)
    #expect(OKLCH(lightness: 0.5, chroma: 0.1, hue: nil) == nil)
    #expect(OKLCH(lightness: -0.1, chroma: 0, hue: nil) == nil)
    #expect(OKLCH(lightness: 1.1, chroma: 0, hue: nil) == nil)
    #expect(OKLCH(lightness: 0.5, chroma: -1, hue: 90) == nil)
    for invalid in [Double.nan, .infinity, -.infinity] {
        #expect(OKLCH(lightness: invalid, chroma: 0, hue: nil) == nil)
        #expect(OKLCH(lightness: 0.5, chroma: invalid, hue: 45) == nil)
        #expect(OKLCH(lightness: 1, chroma: 0, hue: invalid) == nil)
    }
}

@Test
func strictConversionRejectsOutOfGamut() throws {
    let color = try #require(OKLCH(lightness: 0.7, chroma: 0.3, hue: 35))
    #expect(color.rgb == nil)
    #expect(color.linearRGB.red > 1)
}

@Test(arguments: ["FF0000", "00FF00", "0000FF", "00FFFF", "FDFEFD", "0B0B0A", "277D87", "808080"])
func gamutMappingPreservesIntent(hex: String) throws {
    let source = OKLCH(try #require(RGB(hex: hex)))
    #expect(source.mappedToSRGB(at: source.lightness) == source)
    for lightness in [0.0, 0.01, 0.25, 0.5, 0.75, 0.99, 1.0] {
        let stop = source.mappedToSRGB(at: lightness)
        let linear = stop.linearRGB
        for channel in [linear.red, linear.green, linear.blue] {
            #expect(channel.isFinite && (-1e-6...1.000001).contains(channel))
        }
        #expect(stop.lightness == lightness)
        #expect(stop.chroma <= source.chroma)
        #expect(stop.hue == (stop.chroma == 0 ? nil : source.hue))
        #expect(stop == source.mappedToSRGB(at: lightness))
        #expect(stop.rgb != nil)
        if lightness == 0 { #expect(stop.rgb?.hex == "#000000") }
        if lightness == 1 { #expect(stop.rgb?.hex == "#FFFFFF") }
    }
}

@Test
func reducesChromaOnlyAsNeeded() throws {
    let source = OKLCH(try #require(RGB(hex: "FF0000")))
    let light = source.mappedToSRGB(at: 0.9)
    #expect(light.chroma > 0)
    #expect(light.chroma < source.chroma)
    let beyond = try #require(OKLCH(lightness: 0.9, chroma: light.chroma + 0.000002, hue: source.hue))
    #expect(beyond.rgb == nil)
    let interior = try #require(OKLCH(lightness: 0.6, chroma: 0.03, hue: 29))
    #expect(interior.mappedToSRGB(at: 0.6) == interior)
}
