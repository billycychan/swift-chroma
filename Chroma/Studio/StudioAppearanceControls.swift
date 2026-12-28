import ChromaCore
import SwiftUI

struct StudioAppearanceControls: View {
    private var style = StudioAppearance()

    var body: some View {
        let solid = style.effectiveMaterial == .solid
        SettingsForm(isDefault: style.isDefault, reset: style.reset) {
            Section {
                Toggle("Neutral workspace", isOn: style.$neutral)
            } footer: {
                if style.neutral {
                    Text("Using a solid background without glow or grid. Turn off to restore your choices.")
                } else if style.reduceTransparency {
                    Label(
                        "Reduce Transparency is on. Chroma uses a solid background.",
                        systemImage: "accessibility")
                }
            }
            Section("Backdrop") {
                settingsPicker("Material", style.$material).pickerStyle(.segmented)
                    .disabled(style.neutral || style.reduceTransparency)
                adjustment("Background visibility", value: binding(\.visibility)).disabled(solid)
                adjustment("Wallpaper lighting", value: binding(\.lighting), range: -1...1).disabled(solid)
            }
            Section("Canvas") {
                CanvasBackdrop(palette: .sample, canvas: style.effective)
                    .frame(height: 50)
                    .background(Color(nsColor: .windowBackgroundColor))
                    .overlay {
                        HStack(spacing: 4) {
                            ForEach(Palette.sample.colors.indices, id: \.self) { index in
                                RoundedRectangle(cornerRadius: 4).fill(Palette.sample.colors[index].display)
                                    .frame(width: 24, height: 28)
                            }
                        }.padding(5).background(.background, in: .rect(cornerRadius: 8))
                    }
                    .clipShape(.rect(cornerRadius: 8)).accessibilityHidden(true)
                adjustment("Palette glow", value: binding(\.glow))
                Toggle("Canvas grid", isOn: style.$grid)
            }.disabled(style.neutral)
        }
    }

    private func binding(_ key: ReferenceWritableKeyPath<StudioAppearance, Double>) -> Binding<Double> {
        Binding(get: { style[keyPath: key] }, set: { style[keyPath: key] = $0 })
    }

    private func adjustment(
        _ title: LocalizedStringKey, value: Binding<Double>,
        range: ClosedRange<Double> = 0...1
    ) -> some View {
        HStack {
            Text(title).accessibilityHidden(true)
            Spacer()
            Slider(value: value, in: range, step: 0.05) { Text(title) }
                .frame(width: 176).labelsHidden()
                .accessibilityValue(value.wrappedValue.formatted(.percent))
            Text(value.wrappedValue, format: .percent.precision(.fractionLength(0)))
                .monospacedDigit().foregroundStyle(.secondary).frame(width: 55, alignment: .trailing)
                .accessibilityHidden(true)
        }
    }
}
