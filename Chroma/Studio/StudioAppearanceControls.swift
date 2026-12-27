import SwiftUI

struct StudioAppearanceControls: View {
    private var style = StudioAppearance()

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Workspace Appearance").font(.title3.bold())
                Spacer()
                Button("Reset", action: style.reset).buttonStyle(.link)
            }
            Toggle("Neutral workspace", isOn: style.$neutral)
            if style.neutral {
                Text("Uses a solid background without glow or grid. Turn off to restore your settings.")
                    .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            } else {
                Picker("Material", selection: style.$material) {
                    ForEach(StudioAppearance.Material.allCases, id: \.self) { material in
                        Text(material.rawValue).tag(material)
                    }
                }
                .pickerStyle(.segmented).labelsHidden().disabled(style.reduceTransparency)
                if style.reduceTransparency {
                    Label(
                        "Reduce Transparency is on. Chroma uses a solid background.",
                        systemImage: "accessibility"
                    )
                    .font(.callout).foregroundStyle(.secondary)
                }
                adjustment(
                    "Background visibility", symbol: "rectangle.on.rectangle",
                    value: style.$visibility
                )
                .disabled(style.effectiveMaterial == .solid)
                adjustment("Wallpaper lighting", symbol: "sun.max", value: style.$lighting, range: -1...1)
                    .disabled(style.effectiveMaterial == .solid)
                adjustment("Palette glow", symbol: "paintpalette", value: style.$glow)
                Toggle("Canvas grid", isOn: style.$grid)
                    .toggleStyle(.switch).controlSize(.small)
            }
            Divider()
            Text(
                "These settings affect Chroma only. Summit, swatches and exported colors stay unchanged."
            )
            .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
        .padding(22).frame(width: 384).fixedSize(horizontal: false, vertical: true)
    }

    private func adjustment(
        _ title: LocalizedStringKey, symbol: String, value: Binding<Double>,
        range: ClosedRange<Double> = 0...1
    ) -> some View {
        VStack(spacing: 5) {
            HStack {
                Label(title, systemImage: symbol)
                Spacer()
                Text(value.wrappedValue, format: .percent.precision(.fractionLength(0)))
                    .monospacedDigit().foregroundStyle(.secondary)
            }
            Slider(value: value, in: range, step: 0.05) { Text(title) }
                .labelsHidden().accessibilityValue(value.wrappedValue.formatted(.percent))
        }
    }
}

#Preview("Workspace appearance") {
    StudioAppearanceControls()
}
