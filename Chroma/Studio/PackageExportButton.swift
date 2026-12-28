import ChromaCore
import SwiftUI

struct PackageExportButton: View {
    let model: StudioModel
    private var packages: PackageBookmarks { model.packages }
    private struct FileRequest: Identifiable {
        let id = UUID()
        let location: SwiftFileLocation?
    }
    @State private var file: FileRequest?
    let compact: Bool
    let showSnippet: () -> Void

    private enum Destination {
        case picked(URL, remember: Bool)
        case session(URL)
        case remembered(UUID, PackageBookmarks.Access)

        var selection: URL {
            switch self {
            case .picked(let url, _), .session(let url): url
            case .remembered(_, let access): access.folder.deletingLastPathComponent()
            }
        }

        var fromPicker: Bool {
            if case .picked = self { return true }
            return false
        }
    }

    private struct Request {
        let package: DesignPackage
        let destination: Destination
    }

    private struct Pending: Identifiable {
        let id = UUID()
        let request: Request
        let review: PackageReview
    }

    private struct Failure: Identifiable {
        let id = UUID()
        let title: String
        let message: String
        let name: String
    }

    @State private var busy: String?
    @State private var feedback: String?
    @State private var showingSetup = false
    @State private var pending: Pending?
    @State private var failure: Failure?
    @State private var baseline: (folder: URL, system: DesignSystem)?

    private var linked: PackageBookmarks.Entry? {
        packages.packages.first { $0.id == model.options.packageID && $0.name == model.options.module }
    }

    private var folder: URL? {
        if let linked { return URL(filePath: linked.path, directoryHint: .isDirectory) }
        return model.exportDirectory?.appending(path: model.options.module, directoryHint: .isDirectory)
    }

    private var title: String {
        if let busy { return busy }
        if let feedback { return feedback }
        guard folder != nil else {
            guard let file = model.swiftFile else { return compact ? "Xcode" : "Use in Xcode" }
            let name = file.url.lastPathComponent
            return compact || name.count > 20 ? "Review File" : "Review \(name)"
        }
        let name = model.options.module
        let label = compact || name.count > 16 ? "Review" : "Review \(name)"
        guard let baseline, baseline.folder == folder, baseline.system != model.system else { return label }
        let count = Token.allCases.filter { token in
            Appearance.allCases.contains { baseline.system[token, $0] != model.system[token, $0] }
        }.count
        return count == 0 ? label : "\(label) (\(count))"
    }

    var body: some View {
        HStack(spacing: 4) {
            Button(
                title,
                systemImage: feedback != nil
                    ? "checkmark"
                    : folder == nil && model.swiftFile == nil ? "hammer" : "arrow.triangle.2.circlepath"
            ) {
                if let linked {
                    open(linked)
                } else if let directory = model.exportDirectory {
                    start(model.options.module, .session(directory))
                } else {
                    showFile(model.swiftFile)
                }
            }
            .labelStyle(.titleAndIcon)
            .buttonStyle(.borderedProminent)
            .keyboardShortcut("e", modifiers: [.command, .option])
            .help(
                folder.map { "Review changes to \($0.path)" } ?? model.swiftFile.map {
                    "Review changes to \($0.url.path)"
                } ?? "Save selected colors as one Swift file")
            Menu("Export Options", systemImage: "chevron.down") {
                Button("New Swift File…", systemImage: "swift") { showFile(nil) }
                if let current = model.swiftFile {
                    Button("Review \(current.url.lastPathComponent)…", systemImage: "doc.text") {
                        showFile(current)
                    }
                    Button(
                        current.bookmark == nil ? "Disconnect Swift File" : "Forget Swift File",
                        systemImage: "minus.circle"
                    ) { model.forgetFile(current) }
                }
                if !packages.files.isEmpty {
                    Menu("Remembered Files", systemImage: "bookmark") {
                        ForEach(packages.files) { saved in
                            Menu(saved.url.path) {
                                Button("Review Changes…") { showFile(saved) }
                                Button("Forget File") { model.forgetFile(saved) }
                            }
                        }
                    }
                }
                Button("Make a Copy…", systemImage: "square.on.square", action: showSnippet)
                    .keyboardShortcut("e", modifiers: [.command, .shift])
                Divider()
                if folder == nil {
                    Button("Export Swift Package…", systemImage: "shippingbox") { choose() }
                        .help("Advanced · Export all 46 roles, scales and reports as a local Swift package")
                }
                if let folder {
                    Button("Xcode Setup…", systemImage: "hammer") { showingSetup = true }
                    Button("Show in Finder", systemImage: "folder") {
                        if let linked {
                            do {
                                let access = try packages.open(linked)
                                withExtendedLifetime(access) {
                                    NSWorkspace.shared.activateFileViewerSelecting([access.folder])
                                }
                            } catch { report(error, name: linked.name) }
                        } else {
                            NSWorkspace.shared.activateFileViewerSelecting([folder])
                        }
                    }
                    if let linked {
                        Button("Forget This Package", systemImage: "minus.circle") { forget(linked) }
                    } else {
                        Button("Remember on This Mac", systemImage: "bookmark") { remember(folder) }
                    }
                    Button("Choose Another Package…", systemImage: "folder.badge.plus") { choose() }
                }
                if !packages.packages.isEmpty {
                    Menu("Remembered Packages", systemImage: "bookmark") {
                        ForEach(packages.packages) { entry in
                            Menu(entry.path) {
                                Button("Review Changes…") { open(entry) }
                                Button("Forget Package") { forget(entry) }
                            }
                        }
                    }
                }
            }
            .menuIndicator(.hidden).labelStyle(.iconOnly)
            .help("Swift files, copies and advanced package options")
        }
        .disabled(busy != nil)
        .sheet(item: $file) { request in
            SwiftFileSheet(model: model, location: request.location)
        }
        .popover(isPresented: $showingSetup) {
            if let folder {
                PackageSetup(
                    package: DesignPackage(system: model.system, name: model.options.module),
                    folder: folder, appearance: model.appearance)
            }
        }
        .sheet(item: $pending) { item in
            PackageReviewSheet(package: item.request.package, review: item.review) {
                pending = nil
                run(item.request, confirming: item.review)
            }
        }
        .alert(item: $failure) { error in
            Alert(
                title: Text(error.title), message: Text(error.message),
                primaryButton: .default(Text("Choose Folder…")) { choose(error.name) },
                secondaryButton: .cancel())
        }
        .task(id: feedback) {
            guard feedback != nil else { return }
            do {
                try await Task.sleep(for: .seconds(2))
                feedback = nil
            } catch { return }
        }
        .onChange(of: folder) { _, new in
            if baseline?.folder != new {
                baseline = nil
                feedback = nil
            }
        }
        .onChange(of: model.system) { feedback = nil }
    }

    private func showFile(_ location: SwiftFileLocation?) {
        file = FileRequest(location: location)
    }

    private func choose(_ name: String? = nil) {
        guard busy == nil, let window = NSApp.mainWindow ?? NSApp.keyWindow else { return }
        busy = "Choosing…"
        Task {
            let draft = PackageExportPanel(
                name: name ?? model.options.module, directory: model.exportDirectory)
            let selected = await draft.choose(in: window)
            busy = nil
            if let selected {
                start(draft.name, .picked(selected, remember: draft.remember))
            }
        }
    }

    private func open(_ entry: PackageBookmarks.Entry) {
        do {
            start(entry.name, .remembered(entry.id, try packages.open(entry)))
        } catch { report(error, name: entry.name) }
    }

    private func start(_ name: String, _ destination: Destination) {
        let package = DesignPackage(system: model.system, name: name)
        run(Request(package: package, destination: destination))
    }

    private func run(_ request: Request, confirming review: PackageReview? = nil) {
        guard busy == nil else { return }
        let package = request.package
        let previous = folder
        let destination = request.destination
        busy = review == nil ? "Checking…" : "Updating…"
        feedback = nil
        Task {
            defer { busy = nil }
            do {
                let (directory, result) = try await package.export(
                    to: destination.selection, fromPicker: destination.fromPicker, confirming: review)
                guard previous == folder else { return }
                let target = directory.appending(path: package.name, directoryHint: .isDirectory)
                if case .needsConfirmation(let changes) = result {
                    pending = Pending(request: request, review: changes)
                    return
                }
                model.options.module = package.name
                baseline = (target, package.system)
                if case .remembered(let id, _) = destination {
                    model.options.packageID = id
                    model.exportDirectory = nil
                } else {
                    model.options.packageID = nil
                    model.exportDirectory = directory
                    if case .picked(_, true) = destination { remember(target) }
                }
                guard failure == nil else { return }
                if destination.fromPicker && result != .updated {
                    showingSetup = true
                } else if model.system == package.system {
                    let message = result == .unchanged ? "Up to Date" : "Updated"
                    feedback = message
                    AccessibilityNotification.Announcement("\(package.name) \(message)").post()
                }
            } catch { report(error, name: package.name) }
        }
    }

    private func remember(_ folder: URL) {
        do {
            model.options.packageID = try packages.remember(folder)
            model.exportDirectory = nil
        } catch {
            failure = Failure(
                title: "Couldn’t remember this package",
                message: "The package is still available this session. \(error.localizedDescription)",
                name: folder.lastPathComponent)
        }
    }

    private func forget(_ entry: PackageBookmarks.Entry) {
        if entry.id == model.options.packageID {
            model.options.packageID = nil
            model.exportDirectory = nil
            baseline = nil
            feedback = nil
        }
        packages.forget(entry.id)
    }

    private func report(_ error: Error, name: String) {
        failure = Failure(title: "Couldn’t use \(name)", message: error.localizedDescription, name: name)
    }
}
