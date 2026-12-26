import AppKit
import ChromaCore
import Testing

@testable import Chroma

@Test
func sampledScreenColorUsesRoundedSRGBBytes() {
    let sample = NSColor(srgbRed: 0.5, green: 1 / 255, blue: 1, alpha: 1)
    #expect(RGB(screenColor: sample)?.hex == "#8001FF")
}
