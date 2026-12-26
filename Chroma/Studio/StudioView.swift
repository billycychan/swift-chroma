import ChromaCore
import ChromaIntelligence
import SwiftUI

struct StudioView: View {
    @Environment(\.scenePhase) private var phase
    @State private var model: StudioModel
    @State private var showingScale = false

    init(provider: any PaletteIntentProvider) {
        _model = State(initialValue: StudioModel(provider: provider))
    }

    private var colors: [RGB] { model.palette.colors }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            PromptBar(model: model)
            HStack(spacing: 8) {
                ForEach(colors.indices, id: \.self) { index in
                    Swatch(color: colors[index], number: index + 1, selected: index == model.selection) {
                        model.selection = index
                    }
                }
            }
            .frame(minHeight: 210)
            Inspector(color: colors[model.selection], showingScale: $showingScale)
                .onChange(of: model.selection) { showingScale = false }
                .onChange(of: model.palette) { showingScale = false }
        }
        .padding(24)
        .frame(minWidth: 680, minHeight: 400)
        .onChange(of: phase) {
            if phase == .active { model.refreshAvailability() }
        }
        .onDisappear { model.cancel() }
        .toolbar {
            Button(action: model.generate) {
                Label("Generate", systemImage: "shuffle")
            }
            .labelStyle(.titleAndIcon)
            .help("Generate a new palette without AI")
            .keyboardShortcut("g", modifiers: .command)
        }
    }
}

private struct Swatch: View {
    let color: RGB
    let number: Int
    let selected: Bool
    let select: () -> Void

    var body: some View {
        Button(action: select) {
            VStack(alignment: .leading) {
                HStack {
                    Text("0\(number)").font(.body.monospacedDigit())
                    Spacer()
                    if selected {
                        Image(systemName: "checkmark.circle.fill").font(.title2)
                    }
                }
                Spacer()
                Text(color.hex).font(.system(.body, design: .monospaced, weight: .medium))
            }
            .padding(14)
            .foregroundStyle(color.ink)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(color.display, in: .rect(cornerRadius: 14))
            .contentShape(.rect(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .keyboardShortcut(KeyEquivalent(Character(String(number))), modifiers: .command)
        .help("Select color \(number) (⌘\(number))")
        .accessibilityLabel("Color \(number), \(color.hex)")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

private struct Inspector: View {
    let color: RGB
    @Binding var showingScale: Bool

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 12)
                .fill(color.display)
                .frame(width: 50, height: 50)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(.primary.opacity(0.1)))
            VStack(alignment: .leading, spacing: 5) {
                Text("Hex").foregroundStyle(.secondary)
                Text(color.hex).font(.system(.title2, design: .monospaced, weight: .medium))
                    .textSelection(.enabled)
            }
            Divider().frame(height: 38)
            channel("Red", color.red)
            channel("Green", color.green)
            channel("Blue", color.blue)
            Spacer()
            Button("Scale", systemImage: "swatchpalette") { showingScale.toggle() }
                .controlSize(.large)
                .popover(isPresented: $showingScale) { ScalePopover(color: color) }
            CopyButton(value: color.hex) { status in
                Label(status ?? "Copy Hex", systemImage: status == "Copied" ? "checkmark" : "doc.on.doc")
            }
            .keyboardShortcut("c", modifiers: [.command, .shift])
            .controlSize(.large)
        }
    }

    private func channel(_ label: String, _ value: UInt8) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).foregroundStyle(.secondary)
            Text(String(value)).font(.title3.monospacedDigit())
        }
        .frame(minWidth: 48, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

extension RGB {
    var ink: Color { relativeLuminance > 0.179 ? .black : .white }

    var display: Color {
        Color(.sRGB, red: Double(red) / 255, green: Double(green) / 255, blue: Double(blue) / 255)
    }
}
