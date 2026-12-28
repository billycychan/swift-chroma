import SwiftUI

/// The draft belongs to the panel. Only a successful export changes the project.
@MainActor @Observable
final class PackageExportPanel: NSObject, NSOpenSavePanelDelegate {
    var remember = false
    var name: String
    var selectedFolder: URL?

    init(name: String, directory: URL?) {
        self.name = name
        selectedFolder = directory
    }

    func choose(in window: NSWindow) async -> URL? {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = true
        panel.directoryURL = selectedFolder
        panel.prompt = "Continue"
        panel.message =
            "Choose a folder to create a Swift package, or select an existing package to review changes."
        panel.delegate = self
        let accessory = NSHostingView(rootView: PackageOptions(draft: self))
        accessory.setFrameSize(accessory.fittingSize)
        panel.accessoryView = accessory
        panel.isAccessoryViewDisclosed = true
        guard await panel.beginSheetModal(for: window) == .OK else { return nil }
        return panel.url
    }

    func panel(_ sender: Any, didChangeToDirectoryURL url: URL?) {
        selectedFolder = url
    }

    func panelSelectionDidChange(_ sender: Any?) {
        guard let panel = sender as? NSOpenPanel else { return }
        selectedFolder = panel.url ?? panel.directoryURL
    }

    func panel(_ sender: Any, validate url: URL) throws {
        if let issue = DesignPackage.nameIssue(name) {
            (sender as? NSOpenPanel)?.isAccessoryViewDisclosed = true
            throw CocoaError(.fileWriteInvalidFileName, userInfo: [NSLocalizedDescriptionKey: issue])
        }
    }
}
