import AppKit
import ChromaCore
import ChromaIntelligence
import SwiftUI

struct StudioView: View {
    @Environment(\.scenePhase) private var phase
    @State private var model: StudioModel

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
            Inspector(color: colors[model.selection])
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
            .foregroundStyle(color.relativeLuminance > 0.179 ? Color.black : Color.white)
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
    @State private var copyStatus: String?

    var body: some View {
        HStack(spacing: 18) {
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
            Button {
                let pasteboard = NSPasteboard.general
                pasteboard.clearContents()
                copyStatus = pasteboard.setString(color.hex, forType: .string) ? "Copied" : "Copy failed"
            } label: {
                Label(
                    copyStatus ?? "Copy Hex", systemImage: copyStatus == "Copied" ? "checkmark" : "doc.on.doc"
                )
            }
            .keyboardShortcut("c", modifiers: [.command, .shift])
            .controlSize(.large)
            .onChange(of: color) { copyStatus = nil }
            .task(id: copyStatus) {
                guard copyStatus != nil else { return }
                do {
                    try await Task.sleep(for: .seconds(1.5))
                    copyStatus = nil
                } catch { return }
            }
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
    fileprivate var display: Color {
        Color(.sRGB, red: Double(red) / 255, green: Double(green) / 255, blue: Double(blue) / 255)
    }
}
