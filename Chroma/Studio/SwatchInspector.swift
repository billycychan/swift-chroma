import ChromaCore
import SwiftUI

struct SwatchInspector: View {
    let color: RGB
    let selection: Int
    @State private var showingScale = false
    private var copy = CopyPreferences()
    @State private var override: CopyFormat?
    private var format: CopyFormat { override ?? copy.format }

    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 10).fill(color.display).stroke(.primary.opacity(0.1))
                .frame(width: 39, height: 39)
            VStack(alignment: .leading, spacing: 3) {
                Text(color.hex).font(.system(.title3, design: .monospaced, weight: .semibold))
                    .textSelection(.enabled)
                Text("RGB  \(color.red)  \(color.green)  \(color.blue)")
                    .monospacedDigit().font(.callout).foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                showingScale.toggle()
            } label: {
                let scale = PerceptualScale(color)
                HStack(spacing: 6) {
                    HStack(spacing: 0) {
                        ForEach(scale.lightToDark, id: \.self) { index in
                            scale.colors[index].display.frame(width: 12, height: 16)
                        }
                    }
                    .clipShape(.rect(cornerRadius: 4))
                    .overlay { RoundedRectangle(cornerRadius: 4).stroke(.primary.opacity(0.12)) }
                    Text("Scale")
                }
            }
            .accessibilityLabel("Show perceptual scale")
            .help("Inspect OKLCH and copy shades")
            .popover(isPresented: $showingScale) { ScalePopover(color: color) }
            .onChange(of: color) { showingScale = false }
            .onChange(of: selection) { showingScale = false }
            HStack(spacing: 4) {
                CopyButton(value: copy.value(color, as: format)) { status in
                    Label(
                        status ?? "Copy \(format.rawValue)",
                        systemImage: status == "Copied" ? "checkmark" : "doc.on.doc")
                }
                .keyboardShortcut("c", modifiers: [.command, .shift])
                .help(copy.value(color, as: format))
                Menu {
                    Picker("Copy as", selection: Binding(get: { format }, set: { override = $0 })) {
                        ForEach(CopyFormat.allCases, id: \.self) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                } label: {
                    Label("Copy format", systemImage: "chevron.down")
                }
                .menuIndicator(.hidden).labelStyle(.iconOnly).fixedSize()
                .help("Choose Hex, SwiftUI Color or UIColor")
            }
        }
        .controlSize(.large)
    }
}
