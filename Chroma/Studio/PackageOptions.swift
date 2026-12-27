import ChromaCore
import SwiftUI

struct PackageOptions: View {
    @Bindable var draft: PackageExportPanel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            LabeledContent("Package name") {
                TextField("Package name", text: $draft.name)
                    .labelsHidden()
                    .autocorrectionDisabled()
            }
            if let issue = DesignPackage.nameIssue(draft.name) {
                Label(issue, systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.red)
            } else {
                let folder = draft.selectedFolder?.lastPathComponent ?? "Selected folder"
                let path = folder == draft.name ? draft.name : "\(folder)/\(draft.name)"
                Label("\(path)/Package.swift", systemImage: "folder")
                    .font(.callout.monospaced()).lineLimit(1).truncationMode(.head)
                    .help("\(path)/Package.swift")
            }
            Text("\(Token.allCases.count) adaptive colors · Swift 6 · iOS 17+ · macOS 14+")
                .foregroundStyle(.secondary).font(.callout)
        }
        .frame(width: 430, alignment: .leading)
        .padding(.vertical, 8)
    }
}

#Preview("Package options") {
    PackageOptions(draft: PackageExportPanel(name: "ChromaTheme", directory: URL(filePath: "/Summit")))
        .padding()
}
