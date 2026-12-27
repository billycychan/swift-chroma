import ChromaCore
import SwiftUI

struct PackageSetup: View {
    let package: DesignPackage
    let folder: URL
    let appearance: Appearance
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.largeTitle).foregroundStyle(.green).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Use in Xcode").font(.title2.bold())
                    Label(folder.path, systemImage: "folder")
                        .foregroundStyle(.secondary).lineLimit(1).truncationMode(.head)
                        .help(folder.path).textSelection(.enabled)
                }
                Spacer(minLength: 0)
                Text("Start hike")
                    .foregroundStyle(package.system.preview(.actionOnPrimary, appearance).display)
                    .padding(.horizontal, 14).padding(.vertical, 9)
                    .background(package.system.preview(.actionPrimary, appearance).display, in: .capsule)
                    .fixedSize()
                    .accessibilityLabel("Start hike color preview in \(appearance.title)")
                    .help("Preview in \(appearance.title)")
            }
            VStack(alignment: .leading, spacing: 10) {
                Label(
                    "Add the **\(package.name)** folder as a local package in Xcode and link its product to your app target.",
                    systemImage: "1.circle")
                Label("Paste this preview into a new Swift file in your app.", systemImage: "2.circle")
            }
            Text(verbatim: package.quickPreview)
                .font(.callout.monospaced()).textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(.background.secondary, in: .rect(cornerRadius: 12))
            HStack {
                Button("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([folder]) }
                Spacer()
                CopyButton(value: package.quickPreview) { state in
                    Label(state ?? "Copy Preview", systemImage: "doc.on.doc")
                }
                Button("Done") { dismiss() }.keyboardShortcut(.defaultAction)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(22)
        .frame(width: 490)
    }
}

#Preview("Use in Xcode") {
    PackageSetup(
        package: DesignPackage(system: DesignSystem(palette: .sample), name: "ChromaTheme"),
        folder: URL(filePath: "/Projects/Summit/ChromaTheme"), appearance: .light)
}

#Preview("Dark package") {
    let name = "MountainTrailsDesignSystemForSwiftUIApps"
    PackageSetup(
        package: DesignPackage(system: DesignSystem(palette: .sample), name: name),
        folder: URL(filePath: "/Projects/Summit/\(name)"), appearance: .dark
    ).preferredColorScheme(.dark)
}
