import ChromaCore
import SwiftUI

struct CatalogImportSheet: View {
    let url: URL
    let system: DesignSystem
    let apply: (DesignSystem) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var mapping: CatalogMapping?
    @State private var failure: String?
    @State private var showingContrast = false
    @State private var showingChanges = false
    @State private var search = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Review color assets", systemImage: "square.stack.3d.up")
                    .font(.title2.bold())
                Spacer()
                Text(url.lastPathComponent)
                    .lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary)
            }

            if let mapping, !mapping.assets.isEmpty {
                review(mapping)
            } else {
                if let failure {
                    ContentUnavailableView(
                        "Can’t read this catalog", systemImage: "exclamationmark.triangle",
                        description: Text(failure))
                } else if mapping != nil {
                    ContentUnavailableView(
                        "No color sets", systemImage: "swatchpalette",
                        description: Text("Choose a catalog containing at least one named color."))
                } else {
                    ProgressView("Looking for named colors…").frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                HStack {
                    Spacer()
                    cancel
                }
            }
        }
        .padding(20)
        .frame(minWidth: 620, idealWidth: 720, minHeight: 430, idealHeight: 600)
        .task(id: url) {
            do {
                let assets = try await CatalogReader.read(url)
                try Task.checkCancellation()
                mapping = CatalogMapping(assets)
            } catch {
                if !Task.isCancelled { failure = error.localizedDescription }
            }
        }
    }

    private var cancel: some View {
        Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
    }

    @ContentBuilder
    private func review(_ plan: CatalogMapping) -> some View {
        let draft = plan.applying(to: system)
        let conflicts = plan.conflicts
        let skipped = plan.assets.count(where: { $0.issue != nil })
        Text(
            "Names suggest possible matches. Review each mapping before applying it. Only listed values override your theme. Missing slots stay unchanged and the source catalog remains untouched."
        )
        .foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        HStack {
            Text("\(plan.assets.count) sets · \(plan.duplicates.count) duplicates · \(skipped) unsupported")
                .monospacedDigit()
            Spacer()
            Button("Skip All") { mapping?.choices = [:] }
            Button("Use Suggestions") { mapping = CatalogMapping(plan.assets) }
        }
        TextField("Filter by name or token", text: $search).textFieldStyle(.roundedBorder)
        let filtered = plan.assets.filter { asset in
            search.isEmpty || asset.id.localizedStandardContains(search)
                || plan.choices[asset.id]?.rawValue.localizedStandardContains(search) == true
        }
        List(filtered) { asset in
            CatalogAssetRow(
                asset: asset, duplicate: plan.duplicates[asset.id], system: system,
                choice: plan.choices[asset.id], conflicts: conflicts
            ) { mapping?.choices[asset.id] = $0 }
        }
        .listStyle(.inset)
        .clipShape(.rect(cornerRadius: 10))
        if let draft {
            results(draft)
        } else if !plan.choices.isEmpty {
            Label("Resolve the marked mappings to continue.", systemImage: "exclamationmark.triangle")
                .foregroundStyle(.orange)
        }
        HStack {
            Text("\(plan.choices.count) selected").foregroundStyle(.secondary)
            Spacer()
            cancel
            Button("Apply Mappings") {
                guard let draft else { return }
                apply(draft)
                dismiss()
            }
            .disabled(draft == nil || draft == system)
            .keyboardShortcut(.defaultAction)
        }
    }

    private func results(_ draft: DesignSystem) -> some View {
        let checks = draft.contrastChecks
        let failed = checks.filter { $0.passes == false }
        let coverage = ContrastCoverage(checks)
        return HStack {
            Label(
                "Resulting theme",
                systemImage: failed.isEmpty ? "circle.lefthalf.filled" : "exclamationmark.triangle")
            Text(
                "\(coverage.measured)/\(coverage.total) measured · \(coverage.failed) failed · \(coverage.needsVerification) to verify"
            )
            Spacer()
            Button("Changes") { showingChanges = true }
                .popover(isPresented: $showingChanges) {
                    SystemChanges(original: system, draft: draft).padding(16).frame(width: 520, height: 335)
                }
            if !failed.isEmpty {
                Button("View Issues") { showingContrast.toggle() }
                    .popover(isPresented: $showingContrast) {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Contrast after import").font(.headline)
                                ForEach(failed.indices, id: \.self) { index in
                                    let check = failed[index]
                                    let slot = CatalogAssetRow.name(check.appearance)
                                    Text("\(check.foreground.rawValue) on \(check.background.rawValue)")
                                    if let ratio = check.ratio {
                                        Text(
                                            "\(slot) · \(ratio, format: .number.precision(.fractionLength(2)))∶1, target \(check.minimum, format: .number)∶1"
                                        )
                                        .foregroundStyle(.secondary)
                                    }
                                    Divider()
                                }
                            }.padding(16).frame(maxWidth: .infinity, alignment: .leading)
                        }.frame(width: 345, height: 240)
                    }
            }
        }.font(.callout)
    }
}
