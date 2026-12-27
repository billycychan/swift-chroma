import ChromaCore
import SwiftUI

struct ColorEditSource {
    let original: RGB
    let tokenValue: TokenValue?

    var isSystemSample: Bool { tokenValue == .system }

    // Compare with the displayed sample, which can differ from Core's preview on Mac.
    func colorToApply(hex: String) -> RGB? {
        guard let color = RGB(hex: hex), !isSystemSample || color != original else { return nil }
        return color
    }
}

struct ColorEditor: View {
    let source: ColorEditSource
    let apply: (RGB) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var color: RGB
    @State private var hex: String

    init(color: RGB, tokenValue: TokenValue? = nil, apply: @escaping (RGB) -> Void) {
        source = ColorEditSource(original: color, tokenValue: tokenValue)
        self.apply = apply
        _color = State(initialValue: color)
        _hex = State(initialValue: color.hex)
    }

    private var proposed: RGB? { source.colorToApply(hex: hex) }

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
                preview(source.original, source.isSystemSample ? "System sample" : "Original")
                preview(color, "New")
            }
            .clipShape(.rect(cornerRadius: 14))
            .overlay { RoundedRectangle(cornerRadius: 14).stroke(.primary.opacity(0.1)) }
            if source.isSystemSample {
                Text("Pinning a new RGB value replaces the dynamic system color for this appearance.")
                    .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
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
                    color = source.original
                    hex = source.original.hex
                }
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button(source.isSystemSample ? "Pin RGB" : "Apply") {
                    guard let proposed else { return }
                    apply(proposed)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(proposed == nil)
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
