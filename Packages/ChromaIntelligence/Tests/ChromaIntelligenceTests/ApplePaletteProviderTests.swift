import ChromaCore
import FoundationModels
import Testing

@testable import ChromaIntelligence

@Test
func mapsPercentagesAndHarmony() throws {
    let response = AppleIntent(
        hueDegrees: 210, saturationPercent: 45, lightnessPercent: 40, harmony: .analogous)
    let intent = try response.validated()
    #expect(intent.base == HSL(hue: 210, saturation: 0.45, lightness: 0.4))
    #expect(intent.harmony == .analogous)
}

@Test(arguments: [(-1, 0, 0), (360, 100, 100), (4, 101, 0), (0, 0, -1), (4, -1, 0), (359, 50, 101)])
func rejectsOutOfRangeResponses(hue: Int, saturation: Int, lightness: Int) {
    let response = AppleIntent(
        hueDegrees: hue, saturationPercent: saturation, lightnessPercent: lightness, harmony: .triadic)
    #expect(throws: IntentError.invalidResponse) {
        try response.validated()
    }
}

@Test
func convertsSystemStatesWithoutQueryingADevice() {
    #expect(ApplePaletteProvider.availability(for: .available, supportsLocale: true) == .available)
    #expect(
        ApplePaletteProvider.availability(for: .available, supportsLocale: false)
            == .unavailable(.unsupportedLanguage))
    #expect(
        ApplePaletteProvider.availability(for: .unavailable(.deviceNotEligible), supportsLocale: true)
            == .unavailable(.unsupportedDevice))
    #expect(
        ApplePaletteProvider.availability(
            for: .unavailable(.appleIntelligenceNotEnabled), supportsLocale: true) == .unavailable(.disabled))
    #expect(
        ApplePaletteProvider.availability(for: .unavailable(.modelNotReady), supportsLocale: true)
            == .unavailable(.preparing))
}

@Test func mapsBoundedCreativeTreatment() throws {
    let response = AppleIntent(
        hueDegrees: 160, saturationPercent: 45, lightnessPercent: 65, harmony: .analogous, treatment: .tonal)
    #expect(try response.validated().direction == .tonal)
}
