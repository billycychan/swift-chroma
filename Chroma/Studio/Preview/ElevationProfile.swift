import SwiftUI

struct ElevationProfile: View {
    let color: Color

    var body: some View {
        Canvas { context, size in
            let elevations: [CGFloat] = [
                0.1, 0.23, 0.18, 0.28, 0.56, 0.48, 0.72, 0.6, 0.64, 0.38, 0.32, 0.55,
                0.58, 0.84, 0.92, 0.68, 0.73, 0.62, 0.4, 0.47, 0.28, 0.22, 0.1,
            ]
            let points = elevations.enumerated().map { index, y in
                CGPoint(
                    x: CGFloat(index) * size.width / CGFloat(elevations.count - 1), y: (1 - y) * size.height)
            }
            var path = Path()
            path.addLines(points)
            context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: 2, lineJoin: .round))
            path.addLine(to: CGPoint(x: size.width, y: size.height))
            path.addLine(to: CGPoint(x: 0, y: size.height))
            path.closeSubpath()
            context.fill(
                path,
                with: .linearGradient(
                    Gradient(colors: [color.opacity(0.36), color.opacity(0.02)]),
                    startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
        }
    }
}
