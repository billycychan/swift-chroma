import ChromaCore
import SwiftUI

struct PairSwatch: View {
    let check: ContrastCheck

    var body: some View {
        VStack(spacing: 4) {
            Text(check.minimum == 3 ? "◆" : "Aa").font(.title2.weight(.semibold))
                .foregroundStyle(check.displayedInk.display)
                .frame(width: 76, height: 42)
                .background(check.surface.rgb.display, in: .rect(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(.separator))
            Text("FG \(check.displayedInk.hex)")
            Text("BG \(check.surface.rgb.hex)")
        }.font(.caption.monospaced()).foregroundStyle(.secondary)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Foreground \(check.displayedInk.hex), background \(check.surface.rgb.hex)")
    }
}

struct ContrastReview: View {
    let original: DesignSystem
    let draft: DesignSystem
    let samples: ContrastSamples
    let apply: () -> Void
    @Environment(\.dismiss) private var dismiss

    private var changes: [(ContrastCheck, ContrastCheck)] {
        let old = original.contrastChecks(using: samples)
        let new = draft.contrastChecks(using: samples)
        let changed = zip(old, new).filter { before, after in
            before.ratio != after.ratio || before.confidence != after.confidence
                || before.ink != after.ink || before.surface != after.surface
        }
        return changed.sorted { left, right in
            let a = left.0
            let b = right.0
            if (a.passes == false) != (b.passes == false) { return a.passes == false }
            return (a.ratio ?? 0) / a.minimum < (b.ratio ?? 0) / b.minimum
        }
    }

    var body: some View {
        let pairs = changes
        VStack(alignment: .leading, spacing: 14) {
            Text("Review contrast changes").font(.title2.bold())
            if !pairs.isEmpty {
                Text("Before and after · \(pairs.count) affected \(pairs.count == 1 ? "check" : "checks")")
                    .font(.headline)
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        ForEach(pairs.indices, id: \.self) { index in
                            let (before, after) = pairs[index]
                            HStack(spacing: 12) {
                                PairSwatch(check: before)
                                Image(systemName: "arrow.right").accessibilityLabel("Changes to")
                                PairSwatch(check: after)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("\(before.component) · \(before.appearance.title)").font(.headline)
                                    Text("\(before.foreground.rawValue) on \(before.background.rawValue)")
                                        .font(.caption.monospaced())
                                    Text(
                                        "\(before.ratioText) \(before.confidence.title) → \(after.ratioText) \(after.confidence.title)"
                                    ).monospacedDigit()
                                    Text("\(after.resultText) · Target \(after.minimum.formatted())∶1")
                                }.fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }.frame(minHeight: 110, maxHeight: 210)
            }
            Divider()
            SystemChanges(original: original, draft: draft, samples: samples)
            Text("Pinned colors stay fixed until reset. You can undo all changes together.")
                .foregroundStyle(.secondary)
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Apply Changes", action: apply).keyboardShortcut(.defaultAction)
            }
        }.padding(22).frame(width: 650).frame(minHeight: 480, idealHeight: 570)
    }
}

#if DEBUG
    #Preview("Tint review") {
        let original: DesignSystem = {
            var system = DesignSystem(palette: .sample)
            system.set(.color(.white), for: .actionTint, in: .light)
            return system
        }()
        ContrastReview(original: original, draft: original.repairingContrast(), samples: [:]) {}
            .frame(height: 580)
    }
#endif
