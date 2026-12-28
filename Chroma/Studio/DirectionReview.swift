import ChromaCore
import SwiftUI

struct DirectionReview: View {
    let model: StudioModel
    let proposal: DirectionProposal
    let back: (() -> Void)?
    let applied: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var direction: CreativeDirection?
    @State private var keepLocks = true
    @State private var keepPins = true

    init(
        model: StudioModel, proposal: DirectionProposal, back: (() -> Void)? = nil,
        applied: @escaping () -> Void = {}
    ) {
        self.model = model
        self.proposal = proposal
        self.back = back
        self.applied = applied
        _direction = State(initialValue: proposal.recommended)
    }

    private func preview(_ treatment: CreativeDirection?) -> DesignSystem {
        proposal.resolve(
            treatment, over: model.system, locked: keepLocks ? model.locked : [], keepPins: keepPins)
    }

    var body: some View {
        let draft = preview(direction)
        let unchanged = draft == model.system && (keepLocks || model.locked.isEmpty)
        let pins = Token.allCases.reduce(0) { count, token in
            count + Appearance.allCases.count { model.system.isOverridden(token, $0) }
        }
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Review · \(direction?.rawValue.capitalized ?? "Original")").font(.title.bold())
                Spacer()
                Circle().fill(proposal.seed.display).stroke(.primary.opacity(0.12)).frame(
                    width: 16, height: 16)
                Text(proposal.seed.hex).monospaced()
            }
            DisclosureGroup("Compare directions") {
                HStack(spacing: 10) {
                    ForEach(proposal.treatments, id: \.self) { item in option(item) }
                }
            }
            HStack {
                if pins > 0 { Toggle("Keep \(pins) pinned values", isOn: $keepPins) }
                if !model.locked.isEmpty {
                    Toggle("Keep \(model.locked.count) locked swatches", isOn: $keepLocks)
                }
            }
            if direction != nil && keepLocks && model.locked.contains(0)
                && draft.foundations[.primary] != proposal.seed
            {
                Label(
                    "The first swatch is locked. Clear Keep locked swatches to use the seed as primary.",
                    systemImage: "lock.fill"
                ).font(.callout)
            }
            VStack(spacing: 5) {
                paletteRow("Current", model.palette, result: false)
                paletteRow("Result", draft.foundations.palette, result: true)
            }
            Divider()
            SystemChanges(original: model.system, draft: draft)
            HStack {
                Text(
                    unchanged
                        ? "No changes. Try a different direction." : "One undo restores the previous system."
                )
                .font(.callout).foregroundStyle(.secondary)
                Spacer()
                Button(back == nil ? "Cancel" : "Back") {
                    if let back { back() } else { dismiss() }
                }.keyboardShortcut(.cancelAction)
                Button("Apply Direction") {
                    model.accept(proposal, direction: direction, keepLocks: keepLocks, keepPins: keepPins)
                    dismiss()
                    applied()
                }.keyboardShortcut(.defaultAction).disabled(unchanged)
            }
        }.padding(22).frame(width: 620).frame(minHeight: 400, idealHeight: 565)
    }

    private func paletteRow(_ title: String, _ palette: Palette, result: Bool) -> some View {
        HStack(spacing: 6) {
            Text(title).font(.callout.weight(.semibold)).frame(width: 56, alignment: .leading)
            ForEach(palette.colors.indices, id: \.self) { index in
                let color = palette.colors[index]
                let locked = (!result || keepLocks) && model.locked.contains(index)
                HStack(spacing: 3) {
                    if locked {
                        Image(systemName: "lock.fill").font(.caption2)
                    }
                    Text(color.hex).font(.callout.monospaced())
                }
                .foregroundStyle(color.ink)
                .frame(maxWidth: .infinity, minHeight: 30)
                .background(color.display, in: .rect(cornerRadius: 7))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(title) \(BrandFamily.sourceOrder[index].rawValue)")
                .accessibilityValue(color.hex + (locked ? ", locked" : ""))
            }
        }
    }

    private func option(_ treatment: CreativeDirection?) -> some View {
        let palette = preview(treatment).foundations.palette
        let chosen = treatment == direction
        let title = treatment?.rawValue.capitalized ?? "Original"
        return Button {
            direction = treatment
        } label: {
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 0) {
                    ForEach(palette.colors.indices, id: \.self) { index in
                        palette.colors[index].display.frame(height: 53)
                            .overlay {
                                if keepLocks && model.locked.contains(index) {
                                    Image(systemName: "lock.fill").font(.caption)
                                        .foregroundStyle(palette.colors[index].ink)
                                }
                            }
                    }
                }.clipShape(.rect(cornerRadius: 8))
                HStack {
                    Text(title).font(.headline)
                    Spacer()
                    if chosen {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.accentColor)
                    }
                }
            }.padding(8)
                .background(.quaternary.opacity(0.5), in: .rect(cornerRadius: 13))
                .overlay {
                    RoundedRectangle(cornerRadius: 13).strokeBorder(
                        chosen ? Color.accentColor : .clear, lineWidth: 2)
                }
        }.buttonStyle(.plain)
            .accessibilityValue(palette.colors.map(\.hex).joined(separator: ", "))
            .accessibilityAddTraits(chosen ? .isSelected : [])
    }
}
