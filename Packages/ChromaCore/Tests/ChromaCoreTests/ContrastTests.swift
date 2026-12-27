import ChromaCore
import Testing

@Test
func thresholdUsesUnroundedRatio() throws {
    let below = TextContrast(try #require(RGB(hex: "777777")), on: .white)
    let above = TextContrast(try #require(RGB(hex: "767676")), on: .white)
    #expect(!below.normalAA && below.largeAA && !below.largeAAA)
    #expect(above.normalAA && above.largeAAA && !above.normalAAA)
    #expect(TextContrast(.black, on: .white).normalAAA)
    #expect(!TextContrast(.black, on: .black).largeAA)
    for byte in UInt8.min...UInt8.max {
        let gray = RGB(red: byte, green: byte, blue: byte)
        #expect(TextContrast(gray.contrastingInk, on: gray).normalAA)
    }
}

@Test
func coverageSeparatesMeasuredPairsFromRuntimeChecks() {
    var system = DesignSystem(palette: .sample)
    let initial = ContrastCoverage(system.contrastChecks)
    #expect(initial.total == 140 && initial.measured == 8)
    #expect(initial.passed == 8 && initial.failed == 0 && initial.needsVerification == 132)

    func selectionCoverage() -> ContrastCoverage {
        ContrastCoverage(system.contrastChecks.filter { $0.foreground == .selectionForeground })
    }
    system.set(.color(.white), for: .selectionForeground, in: .dark)
    #expect(selectionCoverage().measured == 0)
    system.set(.color(.white), for: .selectionBackground, in: .dark)
    let selection = selectionCoverage()
    #expect(selection.total == 4 && selection.measured == 1 && selection.needsVerification == 3)
    #expect(selection.failed == 1 && selection.passed == 0)
    system.set(.color(.black), for: .selectionBackground, in: .dark)
    #expect(selectionCoverage().passed == 1)
    system.set(nil, for: .selectionBackground, in: .dark)
    #expect(selectionCoverage().needsVerification == 4)
}
