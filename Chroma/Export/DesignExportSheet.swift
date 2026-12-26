import AppKit
import ChromaCore
import SwiftUI

struct DesignExportSheet: View {
    let system: DesignSystem
    let didExport: (String, URL) -> Void

    init(
        system: DesignSystem, name: String = "ChromaTheme",
        didExport: @escaping (String, URL) -> Void = { _, _ in }
    ) {
        self.system = system
        self.didExport = didExport
        _name = State(initialValue: name)
    }
    @State private var name = "ChromaTheme"
    @State private var errorMessage: String?
    @State private var writing = false
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focused: Bool

    var body: some View {
        let package = DesignPackage(system: system, name: name)
        VStack(alignment: .leading, spacing: 18) {
            Label("Export Design System", systemImage: "shippingbox")
                .font(.system(.title, design: .rounded, weight: .bold))
            LabeledContent("Swift package") {
                TextField("Name", text: $name)
                    .controlSize(.large)
                    .focused($focused)
                    .disabled(writing)
            }
            if !package.isValid {
                Text(
                    "Start with an uppercase English letter. Use up to 40 letters or digits and avoid reserved names."
                )
                .foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            VStack(alignment: .leading, spacing: 12) {
                Label(
                    "\(Token.allCases.count) color tokens · SwiftUI, UIKit and AppKit", systemImage: "swift")
                Label("Adaptive Xcode assets and system colors", systemImage: "circle.lefthalf.filled")
                Label("Tonal scales, usage guide and contrast report", systemImage: "doc.text")
                Label("SwiftUI previews for iPhone, iPad and Mac", systemImage: "macbook.and.iphone")
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(16)
            .background(.background.secondary, in: .rect(cornerRadius: 14))
            Text("iOS and iPadOS 17+ · macOS 14+ · Swift 6").foregroundStyle(.secondary)
            if let errorMessage {
                Label(errorMessage, systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.red).fixedSize(horizontal: false, vertical: true)
            }
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction).disabled(writing)
                Button("Choose Folder…") { Task { await write(package) } }
                    .disabled(!package.isValid || writing)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24).frame(width: 476)
        .interactiveDismissDisabled(writing)
        .onAppear { focused = true }
        .onChange(of: name) { errorMessage = nil }
    }

    private func write(_ package: DesignPackage) async {
        guard let window = NSApp.keyWindow, !writing else { return }
        writing = true
        defer { writing = false }
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = true
        panel.prompt = "Export"
        panel.message =
            "Choose the parent folder for \(package.name). Chroma will create the package or update its unchanged generated files."
        guard await panel.beginSheetModal(for: window) == .OK, let directory = panel.url else { return }
        do {
            let result = try await Task.detached {
                let folder = directory.appending(path: package.name)
                if FileManager.default.fileExists(atPath: folder.path) {
                    return try package.regenerate(in: directory)
                }
                return try package.create(in: directory)
            }.value
            didExport(package.name, directory)
            NSWorkspace.shared.activateFileViewerSelecting([result])
            dismiss()
        } catch CocoaError.fileWriteFileExists {
            errorMessage = "This folder already exists. Change the package name or choose another folder."
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview("Design export") {
    DesignExportSheet(system: DesignSystem(palette: .sample))
}
