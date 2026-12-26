import ChromaCore
import Testing

@Test(arguments: [
    "", "#", "abc", "12345", "#12345678", "FFGG00", " 000000", "000000\n", "+12345", "１２３４５６", "##abcd1",
])
func rejectsMalformedHex(_ input: String) {
    #expect(RGB(hex: input) == nil)
}

@Test(arguments: ["#00aB0f", "00AB0F", "00ab0f"])
func normalizesHex(_ input: String) throws {
    let color = try #require(RGB(hex: input))
    #expect(color == RGB(red: 0, green: 171, blue: 15))
    #expect(color.hex == "#00AB0F")
}

@Test(arguments: [UInt8.min, 1, 15, 16, 254, UInt8.max])
func preservesChannelBoundaries(_ value: UInt8) {
    let color = RGB(red: value, green: 255 - value, blue: value)
    #expect(RGB(hex: color.hex) == color)
}
