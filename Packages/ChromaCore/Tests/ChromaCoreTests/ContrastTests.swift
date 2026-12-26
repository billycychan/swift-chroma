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
