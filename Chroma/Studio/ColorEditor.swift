import ChromaCore
import SwiftUI

struct ColorEditor: View {
    let original: RGB
    let apply: (RGB) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var color: RGB
    @State private var hex: String

    init(color: RGB, apply: @escaping (RGB) -> Void) {
        original = color
        self.apply = apply
        _color = State(initialValue: color)
        _hex = State(initialValue: color.hex)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Edit color").font(.title2.bold())
                Spacer()
                ScreenColorButton(apply: { sampled in
                    color = sampled
                    hex = sampled.hex
                })
            }
            HStack(spacing: 0) {
                preview(original, "Original")
                preview(color, "New")
            }
            .clipShape(.rect(cornerRadius: 14))
            .overlay { RoundedRectangle(cornerRadius: 14).stroke(.primary.opacity(0.1)) }
            HStack {
                Text("Hex").frame(width: 48, alignment: .leading)
                TextField("#RRGGBB", text: $hex)
                    .font(.body.monospaced())
                    .accessibilityLabel("Hex color")
                    .onChange(of: hex) {
                        if let parsed = RGB(hex: hex) { color = parsed }
                    }
                if RGB(hex: hex) == nil {
                    Text("Use six hex digits").foregroundStyle(.red)
                }
            }
            channel("Red", color.red, tint: .red) { RGB(red: $0, green: color.green, blue: color.blue) }
            channel("Green", color.green, tint: .green) { RGB(red: color.red, green: $0, blue: color.blue) }
            channel("Blue", color.blue, tint: .blue) { RGB(red: color.red, green: color.green, blue: $0) }
            Divider()
            HStack {
                Button("Reset") {
                    color = original
                    hex = original.hex
                }
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Apply") {
                    guard let parsed = RGB(hex: hex) else { return }
                    apply(parsed)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(RGB(hex: hex) == nil)
            }
        }
        .padding(24).frame(width: 420)
    }

    private func preview(_ value: RGB, _ caption: String) -> some View {
        VStack(spacing: 6) {
            Text(caption).font(.caption)
            Text(value.hex).font(.headline.monospaced())
        }
        .frame(maxWidth: .infinity, minHeight: 106)
        .foregroundStyle(value.ink).background(value.display)
    }

    private func channel(_ name: String, _ byte: UInt8, tint: Color, update: @escaping (UInt8) -> RGB)
        -> some View
    {
        HStack {
            Text(name).frame(width: 48, alignment: .leading)
            Slider(
                value: Binding(
                    get: { Double(byte) },
                    set: {
                        color = update(UInt8(clamping: Int($0.rounded())))
                        hex = color.hex
                    }), in: 0...255
            )
            .tint(tint)
            .accessibilityLabel(name)
            .accessibilityValue(String(byte))
            Text(String(byte)).monospacedDigit().frame(width: 32, alignment: .trailing)
        }
    }
}

#Preview("Color editor") {
    ColorEditor(color: Palette.sample.colors[1]) { _ in }
}
