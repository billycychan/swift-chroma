import ChromaCore
import Testing

@Test
func extractionIsIndependentOfPixelOrder() throws {
    let samples = Palette.sample.colors
    let pixels = samples + Array(repeating: samples[1], count: 50)
    let result = try #require(ExtractedPalette(pixels: pixels))
    #expect(result.sampledCount == 5)
    #expect(result.palette.colors.first == samples[1])
    #expect(Set(result.palette.colors) == Set(samples))
    #expect(result == ExtractedPalette(pixels: pixels.reversed()))
}

@Test
func singleColorReportsGeneratedShades() throws {
    #expect(ExtractedPalette(pixels: []) == nil)
    let result = try #require(ExtractedPalette(pixels: [.white, .white]))
    #expect(result.sampledCount == 1)
    #expect(result.palette.colors[0] == .white)
    #expect(Set(result.palette.colors).count == 5)
}
