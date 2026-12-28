import ChromaCore
import ChromaIntelligence
import SwiftUI

struct DeviceChecklist: Identifiable {
    let id: Appearance
    let checks: [ContrastCheck]

    static func groups(_ checks: [ContrastCheck]) -> [Self] {
        Appearance.allCases.compactMap { mode in
            let pending = checks.filter { $0.appearance == mode && $0.confidence != .exact }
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

extension DesignSystem {
    func contrastChecks(for token: Token, in mode: Appearance, using samples: ContrastSamples = [:])
        -> [ContrastCheck]
    {
        contrastChecks(using: samples).filter {
            $0.involves(token, in: mode)
        }
    }
}

struct AccessibilityReport: View {
    let model: StudioModel
    @State private var draft: DesignSystem?
    @State private var selected: Bool
    @State private var mac: Bool
    @State private var platform: ContrastSamples
    private var samples: ContrastSamples { mac ? platform : [:] }
    @State private var repair: Task<DesignSystem, Never>?
    private var calculating: Bool { repair != nil }
    @State private var message: String?
    @State private var scratch = false
    @State private var pair: PairDraft?
    @State private var pending: DesignSystem?
    @Environment(\.dismiss) private var dismiss

    init(model: StudioModel, selected: Bool = false) {
        self.model = model
        _selected = State(initialValue: selected)
        _mac = State(initialValue: model.canvasPaintsMac)
        _platform = State(initialValue: Appearance.contrastSamples())
    }

    var body: some View {
        let system = model.system
        let all = system.contrastChecks(using: samples)
        let checks = selected ? all.filter { $0.involves(model.canvasToken, in: model.appearance) } : all
        let issues = ContrastIssue.grouped(checks)
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Contrast Assistant").font(.title.bold())
                Spacer()
                Picker("Color source", selection: $mac) {
                    Text("Preview").tag(false)
                    Text("Mac").tag(true)
                }.pickerStyle(.segmented).labelsHidden().fixedSize().disabled(calculating)
            }
            HStack {
                Picker("Scope", selection: $selected) {
                    Text("All roles").tag(false)
                    Text("Selection").tag(true)
                }.pickerStyle(.segmented).labelsHidden().fixedSize().disabled(calculating)
                if selected {
                    Text("\(model.canvasToken.rawValue) · \(model.appearance.title)").font(.callout)
                }
                Spacer()
                Button("Compare Theme…") {
                    pair = nil
                    scratch = true
                }.disabled(calculating)
            }
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 14) {
                    if checks.isEmpty {
                        ContentUnavailableView(
                            "No checks for this role", systemImage: "scope",
                            description: Text("Choose All roles to see the other components."))
                    } else {
                        summary(checks, groups: issues)
                        ForEach(issues) { issue in issueCard(issue) }
                        section(
                            "Unknown backing", checks.filter { !$0.isPlatformDefault && $0.verdict == nil })
                        section("Meets target", checks.filter { !$0.isPlatformDefault && $0.passes == true })
                        let defaults = checks.filter(\.isPlatformDefault)
                        let low = defaults.count { $0.passes == false }
                        section(
                            "Platform defaults" + (low > 0 ? " · \(low) below target" : ""),
                            defaults.sorted { $0.passes == false && $1.passes != false })
                        details(checks)
                    }
                }.padding(.horizontal, 4).padding(.vertical, 6)
            }
            if let message {
                Text(message).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            Divider()
            HStack {
                if !selected && issues.count > 1 {
                    Button("Review All Fixes…") { propose(system) }.disabled(calculating)
                }
                if calculating { ProgressView().controlSize(.small) }
                Spacer()
                Button("Done") { dismiss() }.keyboardShortcut(.cancelAction)
            }
        }.padding(22).frame(minWidth: 600, idealWidth: 690, maxWidth: 900, minHeight: 400, idealHeight: 620)
            .onDisappear { repair?.cancel() }
            .onChange(of: mac) { message = nil }
            .onChange(of: selected) { message = nil }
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
                    ContrastReview(original: system, draft: draft, samples: samples) {
                        model.updateSystem(draft, action: "Change Contrast Colors")
                        self.draft = nil
                    }
                }
            }
    }

    private func summary(_ checks: [ContrastCheck], groups: [ContrastIssue]) -> some View {
        let coverage = ContrastCoverage(checks)
        let count = groups.flatMap(\.checks).count
        let title =
            groups.isEmpty
            ? "No custom pairs below target"
            : "\(count) below target across \(groups.count) \(groups.count == 1 ? "role" : "roles")"
        return VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: groups.isEmpty ? "scope" : "exclamationmark.triangle")
                .font(.title3.weight(.semibold))
            Text(coverage.breakdown)
                .monospacedDigit()
            Text(
                mac
                    ? "Mac estimates use local AppKit colors. Missing colors use preview samples."
                    : "Preview estimates use representative colors. Actual system colors can vary."
            )
            .font(.callout).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(14)
            .background(.quaternary, in: .rect(cornerRadius: 12))
    }

    private func assignment(_ issue: ContrastIssue) -> String {
        let pinned = issue.checks.count { model.system.isOverridden(issue.id, $0.appearance) }
        if pinned == 0 { return "Automatic" }
        return pinned == issue.checks.count ? "Pinned" : "Pinned and automatic"
    }

    private func issueCard(_ issue: ContrastIssue) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if let first = issue.checks.first {
                HStack {
                    Text(issue.id.rawValue).font(.headline.monospaced())
                    Text(assignment(issue))
                        .font(.callout).foregroundStyle(.secondary)
                    Spacer()
                    if first.preferredAdjustment != nil {
                        Button("Review Fix…") { propose(model.system, role: issue.id) }
                            .buttonStyle(.borderedProminent).disabled(calculating)
                            .accessibilityLabel("Review fix for \(issue.id.rawValue)")
                    }
                }
                row(first)
                if first.preferredAdjustment == nil {
                    Text("Both colors are dynamic. Use Pair Lab to try an explicit override.")
                        .font(.callout).foregroundStyle(.secondary)
                }
                if issue.checks.count > 1 {
                    DisclosureGroup("Other affected checks (\(issue.checks.count - 1))") {
                        rows(Array(issue.checks.dropFirst()))
                    }
                }
            }
        }.padding(14).background(.background, in: .rect(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(.separator))
    }

    @ViewBuilder private func section(_ title: String, _ checks: [ContrastCheck]) -> some View {
        if !checks.isEmpty {
            DisclosureGroup("\(title) (\(checks.count))") { rows(checks) }
        }
    }

    private func rows(_ checks: [ContrastCheck]) -> some View {
        LazyVStack(alignment: .leading, spacing: 10) {
            ForEach(checks, id: \.self) { check in
                Divider()
                row(check)
            }
        }.padding(.top, 6)
    }

    private func row(_ check: ContrastCheck) -> some View {
        HStack(spacing: 14) {
            PairSwatch(check: check)
            VStack(alignment: .leading, spacing: 4) {
                Text(check.component).font(.headline)
                Text("\(check.foreground.rawValue) on \(check.background.rawValue)").font(
                    .callout.monospaced())
                Text("\(check.appearance.title) · \(check.confidence.title)").foregroundStyle(.secondary)
                Text("\(check.resultText) · \(check.ratioText) · Target \(check.minimum.formatted())∶1")
                    .font(.callout.weight(.medium)).monospacedDigit()
                if let backing = check.backing {
                    Text("Fill over \(backing.rawValue)").font(.caption).foregroundStyle(.secondary)
                }
            }.fixedSize(horizontal: false, vertical: true).accessibilityElement(children: .combine)
            Spacer(minLength: 0)
            VStack(alignment: .trailing) {
                Button("Pair Lab…") {
                    pair = PairDraft(check, in: model.system, using: samples)
                    scratch = true
                }.disabled(calculating)
                    .accessibilityLabel("Open Pair Lab for \(check.component), \(check.appearance.title)")
                Button("Inspect", systemImage: "scope") {
                    if model.canvas == .gallery && mac {
                        model.appearance = check.appearance
                        model.showInGallery(check.foreground)
                    } else {
                        model.desktop = mac
                        model.reveal(check)
                    }
                    dismiss()
                }.help("Show \(check.component) on the canvas")
                    .accessibilityLabel("Inspect \(check.component), \(check.appearance.title)")
            }.fixedSize()
        }
    }

    private func details(_ checks: [ContrastCheck]) -> some View {
        DisclosureGroup("How contrast is calculated") {
            VStack(alignment: .leading, spacing: 10) {
                Text(
                    "Chroma compares unrounded ratios against 4.5∶1 for text and 3∶1 for essential graphics. Translucent colors use the underlying surface when known. Estimates cannot certify accessibility."
                )
                let groups = DeviceChecklist.groups(checks)
                if !groups.isEmpty {
                    Text("Optional device checks").font(.headline)
                    Text(
                        "Copy a checklist for dynamic colors to test with real materials, artwork and control states."
                    )
                    ForEach(groups) { group in
                        CopyButton(value: group.text) { status in
                            Label(status ?? "Copy \(group.id.title) checklist", systemImage: "doc.on.doc")
                        }
                    }
                }
            }.font(.callout).fixedSize(horizontal: false, vertical: true).padding(.top, 6)
        }
    }

    private func propose(_ system: DesignSystem, role: Token? = nil) {
        message = nil
        let snapshot = samples
        let mode = selected ? model.appearance : nil
        let task = Task.detached(priority: .userInitiated) {
            system.repairingContrast(using: snapshot, only: role, in: mode)
        }
        repair = task
        Task {
            let proposed = await task.value
            repair = nil
            guard !task.isCancelled, system == model.system else { return }
            if proposed != system {
                draft = proposed
            } else {
                message =
                    "No single-color fix preserves the other checks. Try changing both colors in Pair Lab."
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
        if candidates.isEmpty { showInGallery(check.foreground) }
        highlighting = !candidates.isEmpty
        if !candidates.contains(screen), let first = candidates.first { screen = first }
    }
}

#if DEBUG
    #Preview("Contrast Assistant") {
        AccessibilityReport(model: StudioModel(provider: ApplePaletteProvider()))
            .frame(width: 650, height: 460)
    }
    #Preview("Mac defaults") {
        let model = StudioModel(provider: ApplePaletteProvider())
        let _ = { model.desktop = true }()
        AccessibilityReport(model: model).frame(width: 600, height: 420).preferredColorScheme(.dark)
    }
    #Preview("Contrast issues") {
        let model = StudioModel(provider: ApplePaletteProvider())
        let _ = model.setToken(.color(.white), for: .actionTint, in: .light)
        let _ = model.setToken(.color(.white), for: .actionPrimary, in: .light)
        let _ = model.setToken(.color(.white), for: .actionOnPrimary, in: .light)
        AccessibilityReport(model: model).frame(width: 680, height: 650)
    }
#endif
