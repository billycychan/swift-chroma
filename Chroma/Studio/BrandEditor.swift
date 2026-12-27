import ChromaCore
import SwiftUI

struct BrandEditor: View {
    let model: StudioModel
    @State private var hex = ""
    @State private var reviewing: DirectionProposal?
    @State private var family = BrandFamily.primary
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if let reviewing {
                DirectionReview(model: model, proposal: reviewing, back: { self.reviewing = nil })
            } else {
                editor
            }
        }
        .onAppear { hex = model.selected.hex }
    }

    private var editor: some View {
        let seed = RGB(hex: hex)
        let proposal = BrandFoundations(primary: seed ?? model.selected)
        let scale = proposal.scale(family)
        return VStack(alignment: .leading, spacing: 14) {
            Text("Build from a brand color").font(.title2.bold())
            HStack {
                TextField("Primary hex", text: $hex)
                    .font(.body.monospaced()).frame(width: 110)
                ScreenColorButton { hex = $0.hex }
                if seed == nil {
                    Text("Enter six hex digits.").foregroundStyle(.secondary)
                } else {
                    ForEach(BrandFamily.allCases, id: \.self) { item in
                        Button {
                            family = item
                        } label: {
                            RoundedRectangle(cornerRadius: 8).fill(proposal[item].display)
                                .stroke(.primary.opacity(0.12)).frame(height: 40)
                                .overlay {
                                    if family == item {
                                        Image(systemName: "checkmark").foregroundStyle(proposal[item].ink)
                                    }
                                }
                        }
                        .buttonStyle(.plain).help(item.rawValue.capitalized)
                        .accessibilityLabel(item.rawValue.capitalized)
                        .accessibilityAddTraits(family == item ? .isSelected : [])
                    }
                }
            }
            HStack {
                Text(family.rawValue.capitalized).font(.headline)
                Text(proposal[family].hex).monospaced()
                Spacer()
                Text("OKLCH · Click a tone to copy").foregroundStyle(.secondary)
            }
            CopyToneStrip(scale: scale).disabled(seed == nil)
            Text("Review the result or compare three directions. The marked tone preserves the source.")
                .font(.callout).foregroundStyle(.secondary)
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Review Directions…") {
                    if let seed {
                        reviewing = DirectionProposal(
                            seed: seed, recommended: model.options.direction ?? .essential)
                    }
                }.keyboardShortcut(.defaultAction).disabled(seed == nil)
            }
        }
        .padding(22).frame(width: 574)
    }
}
