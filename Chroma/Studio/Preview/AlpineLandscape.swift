import ChromaCore
import SwiftUI

/// A small vector illustration printed with the current palette, with a 300 × 180 artboard.
struct AlpineLandscape: View {
    let palette: Palette
    let dark: Bool

    var body: some View {
        Canvas { context, size in
            context.scaleBy(x: size.width / 300, y: size.height / 180)
            let colors = palette.colors.map(\.display)
            let ink = colors[0]
            let pine = colors[1]
            let mist = colors[2]
            let gold = colors[3]
            let coral = colors[4]
            let sky: [Color] = dark ? [ink, pine, mist] : [coral, gold, mist]
            let canvas = CGRect(x: 0, y: 0, width: 300, height: 180)
            context.fill(
                Path(canvas),
                with: .linearGradient(
                    Gradient(colors: sky), startPoint: .zero, endPoint: CGPoint(x: 0, y: 124)))
            if dark {
                context.fill(Path(canvas), with: .color(.black.opacity(0.34)))
                for index in 0..<32 {
                    let x = (index * 83 + 27) % 300
                    let y = (index * 31 + 14) % 74
                    let d: CGFloat = index.isMultiple(of: 4) ? 1.7 : 0.9
                    context.fill(
                        Path(ellipseIn: CGRect(x: CGFloat(x), y: CGFloat(y), width: d, height: d)),
                        with: .color(.white.opacity(0.8)))
                }
            }
            for radius: CGFloat in [42, 31, 22] {
                let horizontal = radius * (size.height / 180) / max(size.width / 300, 0.001)
                let disc = CGRect(
                    x: 208 - horizontal, y: 53 - radius, width: horizontal * 2, height: radius * 2)
                context.fill(Path(ellipseIn: disc), with: .color(.white.opacity(radius == 22 ? 0.9 : 0.12)))
            }
            func layer(_ points: [(CGFloat, CGFloat)], _ color: Color) {
                var path = Path()
                path.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
                path.closeSubpath()
                context.fill(path, with: .color(color))
            }
            layer([(0, 34), (40, 34), (65, 37), (28, 38), (0, 37)], .white.opacity(0.26))
            layer(
                [(165, 56), (200, 54), (238, 56), (265, 54), (300, 56), (300, 58), (215, 58)],
                .white.opacity(0.25))
            layer(
                [
                    (0, 90), (44, 59), (90, 82), (126, 66), (139, 68), (164, 48), (198, 79),
                    (224, 69), (235, 71), (273, 52), (300, 70), (300, 120), (0, 120),
                ], mist)
            layer([(164, 48), (198, 79), (174, 71), (178, 78), (155, 65)], .white.opacity(0.42))
            layer(
                [
                    (0, 38), (36, 66), (55, 61), (97, 26), (116, 46), (126, 49), (148, 75),
                    (176, 85), (198, 102), (0, 119),
                ], pine)
            layer(
                [
                    (97, 26), (116, 46), (126, 49), (148, 75), (176, 85), (118, 74), (125, 70),
                    (112, 65), (110, 54), (92, 62), (100, 44), (87, 49),
                ], mist.opacity(0.88))
            layer(
                [
                    (72, 47), (97, 26), (116, 46), (126, 49), (135, 60), (111, 48), (108, 52),
                    (98, 36), (97, 45), (91, 42), (80, 49), (84, 42),
                ], .white.opacity(0.85))
            layer(
                [(156, 107), (202, 85), (225, 82), (268, 63), (283, 64), (300, 51), (300, 116)],
                pine.opacity(0.85))
            layer([(0, 102), (300, 102), (300, 180), (0, 180)], mist)
            layer([(0, 102), (300, 102), (238, 110), (168, 113), (50, 125)], .white.opacity(0.24))
            for index in 0..<16 {
                let y = CGFloat(104 + index * 3)
                let x = 208 + CGFloat((index * 7) % 17) - 8
                let radius = CGFloat((index * 13) % 22 + 4)
                layer([(x - radius, y), (x + radius, y), (x, y + 1.6)], .white.opacity(0.75))
            }
            layer(
                [
                    (0, 56), (44, 75), (55, 75), (110, 96), (166, 108), (53, 111),
                    (110, 122), (0, 121),
                ], ink.opacity(0.83))
            layer([(300, 81), (253, 99), (214, 104), (300, 110)], ink.opacity(0.76))
            if dark { context.fill(Path(canvas), with: .color(.black.opacity(0.22))) }
            layer([(0, 103), (43, 116), (72, 132), (146, 149), (82, 154), (146, 180), (0, 180)], pine)
            layer([(300, 110), (252, 127), (208, 146), (135, 160), (92, 180), (300, 180)], ink)
            layer([(0, 122), (112, 162), (195, 180), (0, 180)], ink)
            func tree(_ x: CGFloat, _ y: CGFloat, _ h: CGFloat, _ color: Color) {
                for level in 0..<4 {
                    let tip = y - h + CGFloat(level) * h * 0.18
                    let w = h * (0.095 + CGFloat(level) * 0.034)
                    layer(
                        [(x, tip), (x + w, tip + h * 0.43), (x, tip + h * 0.38), (x - w, tip + h * 0.43)],
                        color)
                }
                layer([(x - h * 0.02, y), (x, y - h * 0.45), (x + h * 0.02, y)], color)
            }
            for index in 0..<18 {
                let i = CGFloat(index)
                let height = CGFloat((index * 53) % 23 + 6)
                tree(i * 6, 109 + i * 2, height + (18 - i) * 1.5, pine)
                tree(300 - i * 6, 116 + i * 2, height + (18 - i) * 1.5, ink)
            }
            for (x, h) in [
                (4, 73), (24, 106), (40, 64), (56, 74), (77, 51), (93, 37), (280, 104), (261, 70), (247, 50),
                (296, 79),
            ] {
                tree(CGFloat(x), 173, CGFloat(h), ink)
            }
            if !dark {
                for (x, y) in [(139, 32), (151, 26), (157, 35)] {
                    let a = CGFloat(x)
                    let b = CGFloat(y)
                    layer([(a - 5, b), (a, b + 1.5), (a + 5, b - 1), (a, b + 3)], ink)
                }
            }
        }
        .accessibilityHidden(true)
    }
}
