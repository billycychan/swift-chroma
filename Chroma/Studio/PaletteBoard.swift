import ChromaCore
import SwiftUI

struct PaletteBoard: View {
    let model: StudioModel
    let edit: () -> Void
    let openBrand: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                Text(model.title)
                    .font(.system(.largeTitle, design: .rounded, weight: .bold)).lineLimit(1)
                    .help(model.title)
                Spacer()
                if !model.locked.isEmpty {
                    Label("\(model.locked.count) locked", systemImage: "lock.fill")
                        .font(.callout).foregroundStyle(.secondary)
                }
                Button("Brand", systemImage: "swatchpalette", action: openBrand)
                    .keyboardShortcut("b")
                ControlGroup {
                    Button("Move left", systemImage: "arrow.left") { model.move(model.selection, by: -1) }
                        .disabled(model.selection == 0).help("Move selected color left")
                    Button("Move right", systemImage: "arrow.right") { model.move(model.selection, by: 1) }
                        .disabled(model.selection == model.palette.colors.count - 1)
                        .help("Move selected color right")
                }.labelsHidden()
                ScreenColorButton(willSample: model.cancel, apply: model.edit)
                Button("Edit", systemImage: "slider.horizontal.3", action: edit).keyboardShortcut("e")
            }
            HStack(spacing: 8) {
                ForEach(model.palette.colors.indices, id: \.self) { index in
                    Swatch(color: model.palette.colors[index], index: index, model: model, edit: edit)
                }
            }
            .containerRelativeFrame(.vertical) { height, _ in min(360, max(160, height - 523)) }
            Text(
                "Moving swatches swaps brand sources. Locks protect swatches during generation. Pins keep individual appearance values fixed."
            )
            .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            SwatchInspector(color: model.selected, selection: model.selection)
        }
    }
}
