import ChromaCore
import SwiftUI

struct ScalePopover: View {
    let source: OKLCH
    let scale: PerceptualScale

    init(color: RGB) {
        source = OKLCH(color)
        scale = PerceptualScale(color)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Perceptual scale").font(.headline)
                Spacer()
                Text("OKLCH").font(.caption.weight(.medium)).foregroundStyle(.secondary)
            }
            HStack(spacing: 16) {
                Text("L  \(source.lightness, format: .percent.precision(.fractionLength(1)))")
                Text("C  \(source.chroma, format: .number.precision(.fractionLength(4)))")
                if let hue = source.hue {
                    Text("H  \(hue, format: .number.precision(.fractionLength(1)))°")
                } else {
                    Text("H  —").accessibilityLabel("Neutral, no hue")
                }
            }.monospacedDigit()
            HStack(spacing: 6) {
                ForEach(scale.colors.indices, id: \.self) { index in
                    let color = scale.colors[index]
                    let isSource = index == scale.sourceIndex
                    CopyButton(value: color.hex) { status in
                        VStack(spacing: 6) {
                            RoundedRectangle(cornerRadius: 9)
                                .fill(color.display)
                                .stroke(.primary.opacity(0.12))
                                .frame(height: 84)
                                .overlay {
                                    if isSource {
                                        Label("Source", systemImage: "circle.inset.filled")
                                            .foregroundStyle(color.ink).font(.caption.weight(.semibold))
                                    }
                                }
                            Text(status ?? color.hex).font(.system(.caption, design: .monospaced))
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .help("Copy \(color.hex)")
                    .accessibilityLabel(
                        "Copy \(isSource ? "source" : "shade") \(index + 1) of 5, \(color.hex)")
                }
            }
            Text("Choose a shade to copy its hex value.").font(.caption).foregroundStyle(.secondary)
        }
        .padding(18)
        .frame(width: 456)
    }
}

#Preview("Scale") {
    ScalePopover(color: Palette.sample.colors[1])
}
