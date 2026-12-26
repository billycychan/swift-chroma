import ChromaCore
import Testing

@Test
func brandFamiliesAreStableAndPreserveSeed() throws {
    let seed = try #require(RGB(hex: "F9CE82"))
    let brand = BrandFoundations(primary: seed)
    #expect(brand == BrandFoundations(primary: seed))
    #expect(brand[.primary] == seed)
    #expect(brand == BrandFoundations(palette: brand.palette))
    #expect(Set(BrandFamily.allCases.map { brand[$0] }).count == 6)
    #expect(brand.scale(.primary).sourceIndex < 5)
    #expect(OKLCH(brand[.neutral]).chroma < 0.022)
}

@Test
func brandScalesDescendAcrossSRGBCube() {
    #expect(TonalScale.levels == [50, 100, 200, 300, 400, 500, 600, 700, 800, 900, 950])
    for r in stride(from: 0, through: 255, by: 51) {
        for g in stride(from: 0, through: 255, by: 51) {
            for b in stride(from: 0, through: 255, by: 51) {
                let source = RGB(red: UInt8(r), green: UInt8(g), blue: UInt8(b))
                let foundations = BrandFoundations(primary: source)
                for family in BrandFamily.allCases {
                    let scale = foundations.scale(family)
                    #expect(scale.colors.count == 11)
                    #expect(scale.colors[scale.sourceIndex] == foundations[family])
                    let values = scale.colors.map { OKLCH($0).lightness }
                    #expect(zip(values, values.dropFirst()).allSatisfy { $0 > $1 })
                    if r == g && g == b { #expect(scale.colors.allSatisfy { OKLCH($0).hue == nil }) }
                }
            }
        }
    }
}
