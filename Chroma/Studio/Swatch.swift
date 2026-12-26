import ChromaCore
import SwiftUI

struct Swatch: View {
    let color: RGB
    let index: Int
    let model: StudioModel
    let edit: () -> Void

    private var locked: Bool { model.locked.contains(index) }
    private var selected: Bool { model.selection == index }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Button {
                model.selection = index
            } label: {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 5) {
                        Text("0\(index + 1)").monospacedDigit()
                        if selected { Image(systemName: "checkmark.circle.fill") }
                    }
                    .font(.headline)
                    Spacer()
                    Text(color.shadeName)
                        .font(.title3.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.74)
                    Text(color.hex).font(.system(.body, design: .monospaced, weight: .medium))
                        .lineLimit(1).minimumScaleFactor(0.8)
                }
                .padding(14)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .keyboardShortcut(KeyEquivalent(Character(String(index + 1))), modifiers: .command)
            .accessibilityLabel("Color \(index + 1), \(color.shadeName), \(color.hex)")
            .accessibilityAddTraits(selected ? .isSelected : [])
            .contextMenu {
                Button("Edit Color…", systemImage: "slider.horizontal.3") {
                    model.selection = index
                    edit()
                }
                CopyButton(value: color.hex) { _ in Label("Copy Hex", systemImage: "doc.on.doc") }
                Divider()
                Button("Move Left", systemImage: "arrow.left") { model.move(index, by: -1) }.disabled(
                    index == 0)
                Button("Move Right", systemImage: "arrow.right") { model.move(index, by: 1) }.disabled(
                    index == 4)
            }
            Button {
                model.toggleLock(index)
            } label: {
                Image(systemName: locked ? "lock.fill" : "lock.open")
                    .frame(width: 28, height: 28)
                    .background(color.ink.opacity(locked ? 0.16 : 0), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(locked ? "Unlock color \(index + 1)" : "Lock color \(index + 1)")
            .help(locked ? "Allow this color to change" : "Keep this color when generating")
            .padding(8)
        }
        .foregroundStyle(color.ink)
        .background(color.display, in: .rect(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16).strokeBorder(.primary.opacity(0.09))
                .allowsHitTesting(false)
        }
    }
}
