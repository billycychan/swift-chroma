import ChromaCore
import SwiftUI

struct ContrastSheet: View {
    let palette: Palette
    let selection: Int
    let theme: InterfaceTheme
    let apply: (InterfaceTheme) -> Void
    @State private var dark = false
    @State private var foreground: RGB
    @State private var surface: RGB
    @State private var accent: RGB
    @State private var customInk: RGB?
    @Environment(\.dismiss) private var dismiss

    init(palette: Palette, selection: Int, theme: InterfaceTheme, apply: @escaping (InterfaceTheme) -> Void) {
        self.palette = palette
        self.selection = selection
        self.theme = theme
        self.apply = apply
        let color = palette.colors[selection]
        _foreground = State(initialValue: color)
        _surface = State(initialValue: color.contrastingInk)
        _accent = State(initialValue: palette.colors[(selection + 1) % palette.colors.count])
    }

    private var ink: RGB { customInk ?? accent.contrastingInk }

    private var draft: InterfaceTheme {
        var edited = theme
        edited[.primaryText, dark: dark] = foreground
        edited[.surface, dark: dark] = surface
        edited[.accent, dark: dark] = accent
        edited[.onAccent, dark: dark] = ink
        return edited
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Contrast Lab").font(.title2.bold())
                Spacer()
                Menu("Start From") {
                    Button("Selected swatch", systemImage: "swatchpalette", action: reset)
                    Divider()
                    Button("Light", systemImage: "sun.max.fill") { load(dark: false) }
                    Button("Dark", systemImage: "moon.fill") { load(dark: true) }
                }
                .fixedSize()
            }
            HStack(alignment: .bottom, spacing: 10) {
                picker(.primaryText, color: foreground) { foreground = $0 }
                Button("Swap text and surface", systemImage: "arrow.left.arrow.right") {
                    (foreground, surface) = (surface, foreground)
                }
                .labelStyle(.iconOnly).help("Swap text and surface")
                picker(.surface, color: surface) { surface = $0 }
                picker(.accent, color: accent) { accent = $0 }
                picker(.onAccent, color: ink) { customInk = $0 }
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 14) {
                        preview(title: "Selected surface", surface: surface)
                        preview(
                            title: surface.contrastingInk == .white ? "White surface" : "Black surface",
                            surface: surface.contrastingInk)
                    }
                    Divider()
                    results
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            Divider()
            HStack {
                Picker("Apply to", selection: $dark) {
                    Text("Light").tag(false)
                    Text("Dark").tag(true)
                }
                .pickerStyle(.segmented)
                .fixedSize()
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Apply Colors") {
                    apply(draft)
                    dismiss()
                }
                .disabled(draft == theme)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 640)
        .frame(minHeight: 528, idealHeight: 574)
    }

    private var results: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("WCAG 2.2").font(.headline)
                Spacer()
                Text("\(dark ? "Dark" : "Light") background stays \(theme[.background, dark: dark].hex)")
                    .foregroundStyle(.secondary)
            }
            Grid(alignment: .leading, horizontalSpacing: 14, verticalSpacing: 10) {
                GridRow {
                    Text("Pair")
                    Text("Ratio")
                    Text("AA")
                    Text("AA large")
                    Text("AAA")
                    Text("AAA large")
                }.foregroundStyle(.secondary)
                result("Text / background", TextContrast(foreground, on: theme[.background, dark: dark]))
                result("Text / surface", TextContrast(foreground, on: surface))
                result("Accent / surface", TextContrast(accent, on: surface))
                result("Button label / accent", TextContrast(ink, on: accent))
            }
            Text(
                "AA requires 4.5∶1 for normal text and 3∶1 for large text. AAA requires 7∶1 and 4.5∶1. Decisions use the full ratio."
            )
            .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func reset() {
        foreground = palette.colors[selection]
        surface = foreground.contrastingInk
        accent = palette.colors[(selection + 1) % palette.colors.count]
        customInk = nil
    }

    private func load(dark: Bool) {
        self.dark = dark
        foreground = theme[.primaryText, dark: dark]
        surface = theme[.surface, dark: dark]
        accent = theme[.accent, dark: dark]
        let label = theme[.onAccent, dark: dark]
        customInk = label == accent.contrastingInk ? nil : label
    }

    private func picker(_ role: ThemeRole, color: RGB, choose: @escaping (RGB) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            let automatic = role == .onAccent && customInk == nil
            Text(automatic ? "On accent · Auto" : role.title).foregroundStyle(.secondary)
            Menu {
                if role == .onAccent {
                    Button("Automatic · \(accent.contrastingInk.hex)") { customInk = nil }
                }
                Section("Palette") {
                    ForEach(palette.colors.indices, id: \.self) { index in
                        let option = palette.colors[index]
                        Button("\(index + 1) · \(option.hex)") { choose(option) }
                    }
                    Button("Black · #000000") { choose(.black) }
                    Button("White · #FFFFFF") { choose(.white) }
                }
                ForEach([false, true], id: \.self) { appearance in
                    Section(appearance ? "Dark" : "Light") {
                        ForEach(ThemeRole.allCases, id: \.self) { source in
                            let option = theme[source, dark: appearance]
                            Button("\(source.title) · \(option.hex)") { choose(option) }
                        }
                    }
                }
            } label: {
                HStack {
                    Circle().fill(color.display).stroke(.primary.opacity(0.2))
                        .frame(width: 14, height: 14)
                    Text(color.hex).font(.body.monospaced())
                }
                .frame(maxWidth: .infinity)
            }
            .accessibilityLabel(role.title)
            .accessibilityValue(automatic ? "Automatic, \(color.hex)" : color.hex)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func preview(title: String, surface: RGB) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                Spacer()
                Text(
                    "\(TextContrast(foreground, on: surface).ratio, format: .number.precision(.fractionLength(2)))∶1"
                )
                .monospacedDigit()
            }.font(.caption.weight(.medium))
            VStack(alignment: .leading, spacing: 10) {
                Text("Field notes").font(.title.bold())
                Text("A collection of colors from the trail.").font(.body)
                Spacer()
                HStack {
                    Text("Explore").font(.headline)
                        .padding(.horizontal, 16).padding(.vertical, 8)
                        .foregroundStyle(ink.display)
                        .background(accent.display, in: Capsule())
                    Text("Details").underline().foregroundStyle(accent.display)
                }
            }
            .padding(18).frame(maxWidth: .infinity, minHeight: 154, alignment: .leading)
            .foregroundStyle(foreground.display)
            .background(surface.display, in: .rect(cornerRadius: 14))
            .overlay { RoundedRectangle(cornerRadius: 14).stroke(.primary.opacity(0.1)) }
        }
    }

    private func result(_ label: String, _ contrast: TextContrast) -> some View {
        GridRow {
            Text(label)
            Text("\(contrast.ratio, format: .number.precision(.fractionLength(2)))∶1").monospacedDigit()
            mark("AA", contrast.normalAA)
            mark("AA large", contrast.largeAA)
            mark("AAA", contrast.normalAAA)
            mark("AAA large", contrast.largeAAA)
        }
        .accessibilityElement(children: .combine)
    }

    private func mark(_ level: String, _ passes: Bool) -> some View {
        Label {
            Text(passes ? "Pass" : "Fail")
        } icon: {
            Image(systemName: passes ? "checkmark.circle.fill" : "xmark.circle")
                .foregroundStyle(passes ? Color.green : Color.red)
        }
        .font(.caption.weight(.medium))
        .accessibilityLabel("\(level), \(passes ? "pass" : "fail")")
    }
}

#Preview("Contrast") {
    ContrastSheet(palette: .sample, selection: 1, theme: InterfaceTheme(palette: .sample)) { _ in }
}
