import ChromaCore
import SwiftUI

struct BrandEditor: View {
    let model: StudioModel
    @State private var hex: String
    @State private var lastValid: RGB
    @State private var reviewing: DirectionProposal?
    @State private var family = BrandFamily.primary
    @Environment(\.dismiss) private var dismiss

    init(model: StudioModel) {
        self.model = model
        _hex = State(initialValue: model.selected.hex)
        _lastValid = State(initialValue: model.selected)
    }

    var body: some View {
        Group {
            if let reviewing {
                DirectionReview(model: model, proposal: reviewing, back: { self.reviewing = nil })
            } else {
                editor
            }
        }
        .onChange(of: hex) {
            if let color = RGB(userInput: hex) { lastValid = color }
        }
    }

    private var editor: some View {
        let seed = RGB(userInput: hex)
        let proposal = BrandFoundations(primary: seed ?? lastValid)
        let scale = proposal.scale(family)
        return VStack(alignment: .leading, spacing: 14) {
            Text("Build from a brand color").font(.title2.bold())
            HStack {
                TextField("Primary hex", text: $hex)
                    .font(.body.monospaced()).frame(width: 110)
                ScreenColorButton { hex = $0.hex }
                HStack {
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
                        .accessibilityValue(proposal[item].hex)
                        .accessibilityAddTraits(family == item ? .isSelected : [])
                    }
                }.disabled(seed == nil)
            }
            HStack {
                Text(family.rawValue.capitalized).font(.headline)
                Text(proposal[family].hex).monospaced()
                Spacer()
                Text(seed == nil ? "Last valid scale" : "OKLCH · Click a tone to copy").foregroundStyle(
                    .secondary)
            }
            CopyToneStrip(scale: scale).disabled(seed == nil)
            if seed == nil {
                Label(
                    "Enter six hex digits, like #277D87. The last valid color is shown.",
                    systemImage: "exclamationmark.circle"
                )
                .font(.callout)
            } else {
                Text("The dot marks the source tone. Review directions before applying changes.")
                    .font(.callout).foregroundStyle(.secondary)
            }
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
