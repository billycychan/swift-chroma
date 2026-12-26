import ChromaCore
import SwiftUI

struct ContrastSheet: View {
    let palette: Palette
    @State private var foreground: RGB
    @State private var background: RGB
    @State private var accent: RGB
    @Environment(\.dismiss) private var dismiss

    init(palette: Palette, selection: Int) {
        self.palette = palette
        let color = palette.colors[selection]
        _foreground = State(initialValue: color)
        _background = State(initialValue: color.contrastingInk)
        _accent = State(initialValue: palette.colors[(selection + 1) % palette.colors.count])
    }

    private var options: [RGB] {
        (palette.colors + [.black, .white]).reduce(into: []) {
            if !$0.contains($1) { $0.append($1) }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Contrast & preview").font(.title2.bold())
                Spacer()
                Button("Done") { dismiss() }.keyboardShortcut(.defaultAction)
            }
            HStack(alignment: .bottom, spacing: 12) {
                picker("Text", value: $foreground)
                Button("Swap text and surface", systemImage: "arrow.left.arrow.right") {
                    (foreground, background) = (background, foreground)
                }
                .labelStyle(.iconOnly).help("Swap text and surface")
                picker("Surface", value: $background)
                picker("Accent", value: $accent)
            }
            HStack(spacing: 14) {
                preview(title: "Selected surface", surface: background)
                preview(
                    title: background.contrastingInk == .white ? "Light surface" : "Dark surface",
                    surface: background.contrastingInk)
            }
            Divider()
            Text("WCAG 2.2 · Selected surface").font(.headline)
            Grid(alignment: .leading, horizontalSpacing: 14, verticalSpacing: 10) {
                GridRow {
                    Text("Pair")
                    Text("Ratio")
                    Text("AA")
                    Text("AA large")
                    Text("AAA")
                    Text("AAA large")
                }.foregroundStyle(.secondary)
                result("Text / surface", TextContrast(foreground, on: background))
                result("Accent / surface", TextContrast(accent, on: background))
                result("Button label / accent", TextContrast(accent.contrastingInk, on: accent))
            }
            Text(
                "AA requires 4.5∶1 for normal text and 3∶1 for large text. AAA requires 7∶1 and 4.5∶1. Decisions use the full ratio."
            )
            .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
        .padding(24).frame(width: 640)
    }

    private func picker(_ name: String, value: Binding<RGB>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(name).foregroundStyle(.secondary)
            HStack {
                Circle().fill(value.wrappedValue.display).stroke(.primary.opacity(0.2)).frame(width: 15)
                Picker(name, selection: value) {
                    ForEach(options, id: \.self) { option in
                        Text(option.hex).tag(option)
                    }
                }.labelsHidden().frame(maxWidth: .infinity)
            }
        }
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
                        .foregroundStyle(accent.contrastingInk.display)
                        .background(accent.display, in: Capsule())
                    Text("Details").underline().foregroundStyle(accent.display)
                }
            }
            .padding(18).frame(maxWidth: .infinity, minHeight: 154, alignment: .leading)
            .foregroundStyle(foreground.display)
            .background(surface.display, in: .rect(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(.primary.opacity(0.1)))
        }
    }

    private func result(_ label: String, _ contrast: TextContrast) -> some View {
        GridRow {
            Text(label)
            Text("\(contrast.ratio, format: .number.precision(.fractionLength(2)))∶1").monospacedDigit()
            mark(contrast.normalAA)
            mark(contrast.largeAA)
            mark(contrast.normalAAA)
            mark(contrast.largeAAA)
        }
    }

    private func mark(_ passes: Bool) -> some View {
        Label {
            Text(passes ? "Pass" : "Fail")
        } icon: {
            Image(systemName: passes ? "checkmark.circle.fill" : "xmark.circle")
                .foregroundStyle(passes ? Color.green : Color.red)
        }
        .font(.caption.weight(.medium))
    }
}

#Preview("Contrast") {
    ContrastSheet(palette: .sample, selection: 1)
}
