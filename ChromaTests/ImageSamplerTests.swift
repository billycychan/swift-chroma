import ChromaCore
import CoreGraphics
import Testing

@testable import Chroma

@Test
func transparentPixelsDoNotAppearAsBlack() throws {
    let space = try #require(CGColorSpace(name: CGColorSpace.sRGB))
    let context = try #require(
        CGContext(
            data: nil, width: 2, height: 1, bitsPerComponent: 8, bytesPerRow: 8,
            space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
    context.clear(CGRect(x: 0, y: 0, width: 2, height: 1))
    context.setFillColor(red: 1, green: 0, blue: 0, alpha: 0.75)
    context.fill(CGRect(x: 1, y: 0, width: 1, height: 1))
    let image = try #require(context.makeImage())
    let pixels = try ImageSampler.sample(image)
    #expect(pixels == [RGB(red: 255, green: 0, blue: 0)])
}
