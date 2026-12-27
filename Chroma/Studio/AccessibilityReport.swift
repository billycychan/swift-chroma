import ChromaCore
import SwiftUI

struct DeviceChecklist: Identifiable {
    let id: Appearance
    let checks: [ContrastCheck]

    static func groups(_ checks: [ContrastCheck]) -> [Self] {
        Appearance.allCases.compactMap { mode in
            let pending = checks.filter { $0.appearance == mode && $0.ratio == nil }
            return pending.isEmpty ? nil : Self(id: mode, checks: pending)
        }
    }

    var text: String {
        let rows = checks.map {
            "- [ ] \($0.foreground.rawValue) on \($0.background.rawValue) · target \($0.minimum.formatted())∶1"
        }
        return (["Verify on device · \(id.title)"] + rows).joined(separator: "\n")
    }
}

struct AccessibilityReport: View {
    let model: StudioModel
    @State private var draft: DesignSystem?
    @State private var filter: Filter = .all
    @State private var calculating = false
    @State private var message: String?
    @State private var scratch = false
    @State private var pair: PairDraft?
    @State private var pending: DesignSystem?
    @Environment(\.dismiss) private var dismiss

    init(model: StudioModel, selected: Bool = false) {
        self.model = model
        _filter = State(initialValue: selected ? .selected : .all)
    }

    private enum Filter: String, CaseIterable {
        case all = "All"
        case failed = "Failures"
        case runtime = "Verify"
        case selected = "Selected token"

        func includes(_ check: ContrastCheck, selection: Token) -> Bool {
            switch self {
            case .all: true
            case .failed: check.passes == false
            case .runtime: check.passes == nil
            case .selected: check.foreground == selection || check.background == selection
            }
        }
    }

    var body: some View {
        let system = model.system
        let checks = system.contrastChecks
        let coverage = ContrastCoverage(checks)
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Contrast report").font(.title.bold())
                Spacer()
                Button("Compare Theme…") {
                    pair = nil
                    scratch = true
                }.disabled(calculating)
            }
            Text(
                "Overall   ·   \(coverage.measured) of \(coverage.total) measured   ·   \(coverage.passed) passed   ·   \(coverage.failed) failed"
            )
            .font(.headline.monospacedDigit())
            VStack(alignment: .leading, spacing: 4) {
                Text("\(coverage.needsVerification) checks use system colors. Verify these on device.")
                Text(
                    "Targets are 4.5∶1 for text and 3∶1 for essential graphics. Check materials, states and artwork in your app."
                )
                .foregroundStyle(.secondary)
            }
            Picker("Checks", selection: $filter) {
                ForEach(Filter.allCases, id: \.self) { item in Text(item.rawValue).tag(item) }
            }.pickerStyle(.segmented).labelsHidden()
            let shown = checks.filter { filter.includes($0, selection: model.canvasToken) }
            List {
                if filter == .runtime {
                    ForEach(DeviceChecklist.groups(shown)) { group in
                        Section {
                            ForEach(group.checks, id: \.self) { check in row(check) }
                        } header: {
                            HStack {
                                Text("\(group.id.title) · \(group.checks.count) to verify")
                                Spacer()
                                CopyButton(value: group.text) { status in
                                    Label(status ?? "Copy checklist", systemImage: "doc.on.doc")
                                }.buttonStyle(.borderless).accessibilityHint(
                                    "Copy the \(group.id.title) checklist")
                            }
                        }
                    }
                } else {
                    ForEach([false, true], id: \.self) { other in
                        ForEach(shown.filter { ($0.passes != false) == other }, id: \.self) { check in
                            row(check)
                        }
                    }
                }
            }.overlay {
                if shown.isEmpty {
                    ContentUnavailableView("No matching checks", systemImage: "checkmark.circle")
                }
            }
            if let message { Text(message).foregroundStyle(.secondary) }
            HStack {
                Button("Review Automatic Fixes") { propose(system) }.disabled(
                    coverage.failed == 0 || calculating)
                if calculating { ProgressView().controlSize(.small) }
                Spacer()
                Button("Done") { dismiss() }.keyboardShortcut(.cancelAction)
            }
        }.padding(22).frame(width: 650).frame(minHeight: 380, idealHeight: 585)
            .sheet(
                isPresented: $scratch,
                onDismiss: {
                    draft = pending
                    pending = nil
                }
            ) {
                if let pair {
                    PairLab(model: model, pair: pair) { pending = $0 }
                } else {
                    ContrastSheet(palette: model.palette, selection: model.selection, theme: model.theme) {
                        pending = model.comparisonDraft($0)
                    }
                }
            }
            .sheet(isPresented: Binding(get: { draft != nil }, set: { if !$0 { draft = nil } })) {
                if let draft {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Review contrast changes").font(.title2.bold())
                        SystemChanges(original: system, draft: draft)
                        let pairs = Array(zip(checks, draft.contrastChecks)).filter {
                            $0.0.ratio != $0.1.ratio
                        }
                        ScrollView {
                            VStack(alignment: .leading, spacing: 5) {
                                ForEach(pairs.indices, id: \.self) { index in
                                    let (before, after) = pairs[index]
                                    Text(
                                        "\(before.appearance.title) · \(before.foreground.rawValue) on \(before.background.rawValue)   \(ratio(before)) → \(ratio(after))"
                                    )
                                }
                            }.frame(maxWidth: .infinity, alignment: .leading)
                        }.frame(maxHeight: 110)
                        Text("Check pins and automatic changes. You can undo all changes together.")
                            .foregroundStyle(.secondary)
                        HStack {
                            Spacer()
                            Button("Cancel") { self.draft = nil }.keyboardShortcut(.cancelAction)
                            Button("Apply Changes") {
                                model.updateSystem(draft, action: "Change Contrast Colors")
                                self.draft = nil
                            }.keyboardShortcut(.defaultAction)
                        }
                    }.padding(22).frame(width: 560)
                }
            }
    }

    private func ratio(_ check: ContrastCheck) -> String {
        guard let value = check.ratio else { return "Verify on device" }
        return value.formatted(.number.precision(.fractionLength(2))) + "∶1"
    }

    private func row(_ check: ContrastCheck) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(check.foreground.rawValue) on \(check.background.rawValue)").monospaced()
                Text("\(check.appearance.title) · target \(check.minimum.formatted())∶1").font(.callout)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if check.passes == false {
                Label("Fail \(ratio(check))", systemImage: "exclamationmark.triangle").foregroundStyle(
                    .orange)
                Menu("Fix") {
                    ForEach([check.foreground, check.background], id: \.self) { token in
                        Button("Adjust \(token.rawValue)") {
                            propose(model.system, failure: check, token: token)
                        }
                    }
                }.fixedSize().disabled(calculating)
            } else {
                Text(check.passes == nil ? "Verify on device" : "Pass \(ratio(check))").foregroundStyle(
                    .secondary)
            }
            Button("Pair Lab", systemImage: "rectangle.split.2x1") {
                pair = PairDraft(check, in: model.system)
                scratch = true
            }.labelStyle(.iconOnly).buttonStyle(.borderless).help("Try this pair in Pair Lab").disabled(
                calculating)
            Button("Inspect", systemImage: "scope") {
                model.reveal(check)
                dismiss()
            }.labelStyle(.iconOnly).buttonStyle(.borderless).help("Inspect \(check.foreground.rawValue)")
        }.padding(.vertical, 4)
    }

    private func propose(_ system: DesignSystem, failure: ContrastCheck? = nil, token: Token? = nil) {
        calculating = true
        message = nil
        Task {
            defer { calculating = false }
            let proposed = await Task.detached(priority: .userInitiated) { () -> DesignSystem? in
                if let failure, let token { return system.repairing(failure, adjusting: token) }
                return system.repairingContrast()
            }.value
            guard system == model.system else { return }
            if let proposed, proposed != system {
                draft = proposed
            } else {
                message = "No safe single-color adjustment found. Try the other color or inspect the pair."
            }
        }
    }
}

extension StudioModel {
    /// Prefer an example where the selected ink and its background both occur.
    func reveal(_ check: ContrastCheck) {
        canvas = .summit
        example = nil
        if check.foreground.macOnly || check.background.macOnly { desktop = true }
        inspect(check.foreground, in: check.appearance)
        interacting = false
        let examples = SummitScreen.allCases.filter { $0.tokens(desktop: desktop).contains(check.foreground) }
        let pairs = examples.filter { $0.tokens(desktop: desktop).contains(check.background) }
        let candidates = pairs.isEmpty ? examples : pairs
        highlighting = !candidates.isEmpty
        if !candidates.contains(screen), let first = candidates.first { screen = first }
    }
}
