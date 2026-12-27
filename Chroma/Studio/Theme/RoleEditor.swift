import ChromaCore
import ChromaIntelligence
import SwiftUI

struct RoleEditor: View {
    let model: StudioModel
    let role: ThemeRole
    let dark: Bool
    @State private var hex = ""

    private var color: RGB { model.theme[role, dark: dark] }
    private var appearance: Appearance { dark ? .dark : .light }
    private var source: ColorEditSource {
        ColorEditSource(original: color, tokenValue: model.system[role.token, appearance])
    }
    private var options: [RGB] { model.palette.colors + [.white, .black] }

    var body: some View {
        let proposed = source.colorToApply(hex: hex)
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label(role.title, systemImage: role.symbol).font(.headline)
                Spacer()
                Label(dark ? "Dark" : "Light", systemImage: dark ? "moon.fill" : "sun.max.fill")
                    .foregroundStyle(.secondary)
            }
            if source.isSystemSample {
                Text("This is a system sample. Choosing a color pins a fixed RGB value for this appearance.")
                    .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 6) {
                ForEach(options.indices, id: \.self) { index in
                    let option = options[index]
                    Button {
                        select(option)
                    } label: {
                        RoundedRectangle(cornerRadius: 9)
                            .fill(option.display)
                            .stroke(.primary.opacity(0.12))
                            .frame(height: 37)
                            .overlay {
                                if option == color {
                                    Image(systemName: "checkmark").bold().foregroundStyle(color.ink)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    .help(option.hex)
                    .accessibilityLabel("Use \(option.shadeName), \(option.hex)")
                    .accessibilityAddTraits(option == color ? .isSelected : [])
                }
            }
            HStack {
                RoundedRectangle(cornerRadius: 6).fill(color.display).stroke(.quaternary)
                    .frame(width: 24, height: 24)
                TextField("#RRGGBB", text: $hex)
                    .font(.body.monospaced())
                    .accessibilityLabel("Custom hex")
                    .onSubmit { applyHex() }
                Button(source.isSystemSample ? "Pin RGB" : "Apply", action: applyHex)
                    .disabled(proposed == nil || proposed == color)
                CopyButton(value: color.hex) { status in
                    Image(systemName: status == "Copied" ? "checkmark" : "doc.on.doc")
                }.accessibilityLabel("Copy \(color.hex)")
            }
            if RGB(hex: hex) == nil {
                Text("Enter six hex digits.").foregroundStyle(.secondary)
            }
            Divider()
            contrast
            Divider()
            HStack {
                Text(".\(role.rawValue)").font(.body.monospaced()).foregroundStyle(.secondary)
                Spacer()
                Button("Reset Color", systemImage: "arrow.counterclockwise") {
                    model.setToken(nil, for: role.token, in: appearance)
                }
                .disabled(!model.system.isOverridden(role.token, appearance))
            }
        }
        .padding(18)
        .frame(width: 342)
        .onAppear { hex = color.hex }
        .onChange(of: color) { hex = color.hex }
    }

    @ContentBuilder private var contrast: some View {
        let text = role.inkRole
        let ratio = model.theme.textContrast(text, dark: dark)
        VStack(alignment: .leading, spacing: 8) {
            if text == .primaryText {
                pair(.background)
                pair(.surface)
            } else {
                pair(.accent)
            }
            if ratio < 4.5 {
                if let fix = model.theme.suggestedInk(for: text, dark: dark) {
                    Button(
                        "Set \(text.title.lowercased()) to \(fix.hex) for AA", systemImage: "wand.and.stars"
                    ) {
                        model.setColor(fix, for: text, dark: dark)
                    }.buttonStyle(.borderedProminent)
                } else {
                    Text(
                        "Bring the background and surface closer in brightness so one text color can pass on both."
                    )
                    .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func pair(_ base: ThemeRole) -> some View {
        let foreground = model.theme[base.inkRole, dark: dark]
        let surface = model.theme[base, dark: dark]
        let ratio = foreground.contrastRatio(with: surface)
        return HStack {
            Text("Aa").font(.headline).foregroundStyle(foreground.display)
                .frame(width: 34, height: 26).background(surface.display, in: .rect(cornerRadius: 7))
            Text("Text on \(base.title.lowercased())")
            Spacer()
            ContrastValue(ratio: ratio)
        }
    }

    private func applyHex() {
        guard let parsed = source.colorToApply(hex: hex) else { return }
        select(parsed)
    }

    private func select(_ color: RGB) {
        model.setColor(color, for: role, dark: dark)
        hex = color.hex
    }
}

#Preview("Repair a button label") {
    let model = StudioModel(provider: ApplePaletteProvider())
    let _ = model.setColor(.white, for: .accent, dark: false)
    RoleEditor(model: model, role: .accent, dark: false)
}
