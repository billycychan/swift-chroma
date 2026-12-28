import ChromaCore
import SwiftUI

struct PackageReviewSheet: View {
    let package: DesignPackage
    private var folder: URL { review.folder }
    let review: PackageReview
    let update: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Review Changes").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                    Spacer()
                    let count = Set(review.changes.map(\.token)).count
                    if count > 0 {
                        Text(count == 1 ? "1 role changed" : "\(count) roles changed")
                            .font(.callout).foregroundStyle(.secondary)
                    }
                }
                Label(folder.path, systemImage: "folder")
                    .foregroundStyle(.secondary).lineLimit(1).truncationMode(.head)
                    .help(folder.path).textSelection(.enabled)
            }.padding(20)
            Divider()
            Form {
                if review.previous == nil {
                    Label(
                        "This package has no comparable color report. Review the file list before updating.",
                        systemImage: "exclamationmark.triangle")
                } else if review.changes.isEmpty {
                    Text("The color roles match. Other generated files have changed.")
                }
                ForEach(Appearance.allCases, id: \.self) { mode in
                    let changes = review.changes.filter { $0.appearance == mode }
                    if !changes.isEmpty {
                        Section(mode.title) {
                            if changes.contains(where: {
                                $0.token == .actionPrimary || $0.token == .actionOnPrimary
                            }),
                                let fill = review.previous?[.actionPrimary]?[mode],
                                let ink = review.previous?[.actionOnPrimary]?[mode]
                            {
                                HStack {
                                    ActionColorSample(title: "Package", fill: fill, ink: ink)
                                    Image(systemName: "arrow.right").foregroundStyle(.secondary)
                                        .accessibilityHidden(true)
                                    ActionColorSample(
                                        title: "Draft", fill: package.system[.actionPrimary, mode],
                                        ink: package.system[.actionOnPrimary, mode])
                                }.padding(.vertical, 6)
                            }
                            ForEach(changes, id: \.token) { change in
                                HStack {
                                    Text(change.token.rawValue).font(.callout.monospaced())
                                    Spacer()
                                    value(change.before)
                                    Image(systemName: "arrow.right").foregroundStyle(.secondary)
                                    value(change.after)
                                }
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel(
                                    "\(mode.title), \(change.token.rawValue), from \(description(change.before)) to \(description(change.after))"
                                )
                            }
                        }
                    }
                }
                Section {
                    DisclosureGroup("Files to update (\(review.paths.count))", isExpanded: $showFiles) {
                        ForEach(review.paths, id: \.self) { path in
                            Text(path).font(.caption.monospaced()).textSelection(.enabled)
                        }
                    }
                }
            }.formStyle(.grouped)
            Divider()
            HStack(spacing: 12) {
                Text("Every target using this package gets the changes on its next build.")
                    .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Update Package", action: update).keyboardShortcut(.defaultAction)
            }.padding(20)
        }
        .frame(minWidth: 540, idealWidth: 590, minHeight: 400, idealHeight: 480)
        .onAppear { showFiles = review.changes.isEmpty }
    }

    @State private var showFiles = false

    private func description(_ value: TokenValue) -> String {
        if case .color(let color) = value { return color.hex }
        return "System"
    }

    private func value(_ value: TokenValue) -> some View {
        HStack(spacing: 6) {
            if case .color(let color) = value {
                RoundedRectangle(cornerRadius: 4).fill(color.display)
                    .overlay { RoundedRectangle(cornerRadius: 4).stroke(.primary.opacity(0.16)) }
                    .frame(width: 16, height: 16)
            } else {
                Image(systemName: "macwindow")
            }
            Text(description(value)).font(.callout.monospaced())
        }.frame(minWidth: 90, alignment: .leading)
    }

}

struct ActionColorSample: View {
    let title: String
    let fill: TokenValue
    let ink: TokenValue

    var body: some View {
        VStack(spacing: 8) {
            Text(title).font(.subheadline).foregroundStyle(.secondary)
            if case .color(let background) = fill, case .color(let label) = ink {
                Label("Start hike", systemImage: "figure.hiking")
                    .font(.headline).foregroundStyle(label.display)
                    .padding(.horizontal, 22).padding(.vertical, 10)
                    .background(background.display, in: .capsule)
                let ratio = label.contrastRatio(with: background)
                Text("Contrast \(ratio, format: .number.precision(.fractionLength(2)))∶1")
                    .font(.callout.monospacedDigit())
                if ratio < 4.5 {
                    Label("Below 4.5∶1", systemImage: "exclamationmark.triangle").font(.caption)
                }
            } else {
                Text("Resolves in the app").font(.callout)
            }
        }.frame(maxWidth: .infinity).accessibilityElement(children: .combine)
    }
}
