import ChromaCore
import SwiftUI

extension PerceptualScale {
    // Keep the original indices so the source marker follows the exact seed.
    var lightToDark: [Int] { Array(colors.indices.reversed()) }
}

struct CopyToneStrip: View {
    let scale: TonalScale

    var body: some View {
        HStack(spacing: 3) {
            ForEach(scale.colors.indices, id: \.self) { index in
                let color = scale.colors[index]
                CopyButton(value: color.hex) { status in
                    VStack {
                        if index == scale.sourceIndex { Image(systemName: "circle.inset.filled") }
                        if let status {
                            Image(systemName: status == "Copied" ? "checkmark" : "exclamationmark.triangle")
                        } else {
                            Text("\(TonalScale.levels[index])").monospacedDigit()
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 86).foregroundStyle(color.ink)
                    .background(color.display, in: .rect(cornerRadius: 7))
                }.buttonStyle(.plain).help(color.hex)
                    .accessibilityLabel("Copy tone \(TonalScale.levels[index]), \(color.hex)")
                    .accessibilityValue(index == scale.sourceIndex ? "Source tone" : "")
            }
        }
    }
}

struct ScalePopover: View {
    let color: RGB
    @State private var brandTones = false
    let source: OKLCH
    let scale: PerceptualScale

    init(color: RGB) {
        self.color = color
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
            Picker("Scale", selection: $brandTones) {
                Text("5 quick shades").tag(false)
                Text("11 brand tones").tag(true)
            }.pickerStyle(.segmented).labelsHidden()
            if brandTones {
                CopyToneStrip(scale: TonalScale(color))
            } else {
                HStack(spacing: 6) {
                    ForEach(scale.lightToDark, id: \.self) { index in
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
                            "Copy \(isSource ? "source" : "shade") \(scale.colors.count - index) of 5, \(color.hex)"
                        )
                    }
                }
            }
            Text("Light to dark · The marker shows the source. Click to copy hex.").font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(18)
        .frame(width: 456)
    }
}

#Preview("Scale") {
    ScalePopover(color: Palette.sample.colors[1])
}
