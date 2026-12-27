import SwiftUI

struct PackageExportButton: View {
    let model: StudioModel
    let compact: Bool
    let showSnippet: () -> Void
    @State private var writing = false
    @State private var feedback: String?
    @State private var showingSetup = false
    @State private var failure: ExportFailure?

    private struct ExportFailure {
        let message: String
        let name: String
        let selection: URL
    }

    private var folder: URL? {
        model.exportDirectory?.appending(path: model.options.module, directoryHint: .isDirectory)
    }

    private var title: String {
        if writing { return "Exporting…" }
        if let feedback { return feedback }
        guard folder != nil else { return compact ? "Export" : "Export Swift Package" }
        if compact { return "Update" }
        let name = model.options.module
        return name.count > 16 ? "Update Package" : "Update \(name)"
    }

    var body: some View {
        HStack(spacing: 4) {
            Button(title, systemImage: feedback == nil ? "shippingbox" : "checkmark") {
                start(choose: folder == nil)
            }
            .labelStyle(.titleAndIcon)
            .buttonStyle(.borderedProminent)
            .keyboardShortcut("e", modifiers: [.command, .option])
            .help(folder.map { "Update \($0.path)" } ?? "Export your design system as a Swift package")
            .accessibilityLabel(folder == nil ? "Export Swift Package" : "Update \(model.options.module)")
            Menu("Export Options", systemImage: "chevron.down") {
                if let folder {
                    Button("Use in Xcode…", systemImage: "hammer") { showingSetup = true }
                    Button("Show in Finder", systemImage: "folder") {
                        NSWorkspace.shared.activateFileViewerSelecting([folder])
                    }
                    Button("Export As…", systemImage: "shippingbox") { start(choose: true) }
                    Divider()
                }
                Button("Export Snippet…", systemImage: "square.and.arrow.up", action: showSnippet)
                    .keyboardShortcut("e", modifiers: [.command, .shift])
            }
            .menuIndicator(.hidden).labelStyle(.iconOnly)
            .help("Export options and snippets")
        }
        .disabled(writing)
        .popover(isPresented: $showingSetup) {
            if let folder {
                PackageSetup(
                    package: DesignPackage(system: model.system, name: model.options.module),
                    folder: folder, appearance: model.appearance)
            }
        }
        .alert("Couldn’t export package", item: $failure) { error in
            Button("Export As…") { start(choose: true, retry: error) }
            Button("Cancel", role: .cancel) {}
        } message: { error in
            Text(error.message)
        }
        .task(id: feedback) {
            guard feedback != nil else { return }
            do {
                try await Task.sleep(for: .seconds(2))
                feedback = nil
            } catch { return }
        }
        .onChange(of: folder) { feedback = nil }
    }

    private func start(choose: Bool, retry: ExportFailure? = nil) {
        guard !writing, let window = NSApp.mainWindow ?? NSApp.keyWindow else { return }
        writing = true
        feedback = nil
        Task {
            defer { writing = false }
            let name: String
            let selection: URL
            if choose {
                let draft = PackageExportPanel(
                    name: retry?.name ?? model.options.module,
                    directory: retry?.selection ?? model.exportDirectory)
                guard let chosen = await draft.choose(in: window) else { return }
                selection = chosen
                name = draft.name
            } else {
                guard let directory = model.exportDirectory else { return }
                selection = directory
                name = model.options.module
            }
            let package = DesignPackage(system: model.system, name: name)
            let previous = folder
            do {
                let (directory, result) = try await package.export(to: selection, fromPicker: choose)
                guard previous == folder else { return }
                if result == .needsConfirmation {
                    let target = directory.appending(path: package.name)
                    guard await confirmUpdate(target, in: window) else { return }
                    _ = try await package.export(to: directory, fromPicker: false)
                }
                guard previous == folder else { return }
                if choose {
                    model.options.module = package.name
                    model.exportDirectory = directory
                    showingSetup = true
                } else {
                    let message = result == .unchanged ? "Up to Date" : "Updated"
                    feedback = message
                    AccessibilityNotification.Announcement("\(package.name) \(message)").post()
                }
            } catch {
                failure = ExportFailure(message: error.localizedDescription, name: name, selection: selection)
            }
        }
    }

    private func confirmUpdate(_ target: URL, in window: NSWindow) async -> Bool {
        let alert = NSAlert()
        alert.messageText = "Update \(target.lastPathComponent)?"
        alert.informativeText =
            "There’s a Chroma package at \(target.path). Updating it changes the colors for every target that uses this package."
        alert.addButton(withTitle: "Update Package")
        alert.addButton(withTitle: "Cancel")
        return await alert.beginSheetModal(for: window) == .alertFirstButtonReturn
    }
}
