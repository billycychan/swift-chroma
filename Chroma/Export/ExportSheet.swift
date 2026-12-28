import AppKit
import ChromaCore
import SwiftUI
import UniformTypeIdentifiers

enum ExportScope: String, CaseIterable {
    case theme = "Theme"
    case palette = "Palette"

    func snippet(for system: DesignSystem, format: PaletteExport.Format, prefix: String) -> PaletteExport {
        switch self {
        case .theme: PaletteExport(theme: system.sampleTheme, format: format, prefix: prefix)
        case .palette: PaletteExport(palette: system.foundations.palette, format: format, prefix: prefix)
        }
    }
}

struct ExportSheet: View {
    let system: DesignSystem
    init(system: DesignSystem, defaults: SnippetDefaults = SnippetDefaults()) {
        self.system = system
        _scope = State(initialValue: defaults.scope)
        _format = State(initialValue: defaults.format)
        _prefix = State(initialValue: defaults.prefix)
    }

    @State private var scope: ExportScope
    private var useTheme: Bool { scope == .theme }
    @State private var format: PaletteExport.Format
    @State private var prefix: String
    @State private var failure: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Make a Copy").font(.title2.bold())
            Picker("Content", selection: $scope) {
                ForEach(ExportScope.allCases, id: \.self) { option in
                    Text(option.rawValue).tag(option)
                }
            }.pickerStyle(.segmented)
            snippet(scope.snippet(for: system, format: format, prefix: prefix))
        }
        .padding(24)
        .frame(minWidth: 530, idealWidth: 616, minHeight: 456, idealHeight: 510)
        .onChange(of: scope) { failure = nil }
    }

    private func snippet(_ output: PaletteExport) -> some View {
        let snippet = try? output.copySnippet()
        return VStack(alignment: .leading, spacing: 16) {
            if let notice = output.scopeNotice {
                Label(notice, systemImage: "info.circle")
                    .font(.callout).fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 16) {
                Picker("Format", selection: $format) {
                    ForEach(PaletteExport.Format.allCases, id: \.self) { type in
                        Text(type.rawValue).tag(type)
                    }
                }.fixedSize()
                LabeledContent("Name prefix") {
                    TextField("Name prefix", text: $prefix, prompt: Text("Chroma"))
                        .labelsHidden()
                        .frame(maxWidth: 180)
                }
                Spacer()
                if output.isValid {
                    Text(output.filename)
                        .font(.callout.monospaced())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .help(output.filename)
                }
            }
            Group {
                if let snippet {
                    if format == .catalog {
                        CatalogPreview(output: output)
                    } else {
                        ScrollView([.horizontal, .vertical]) {
                            Text(verbatim: snippet.text)
                                .font(.body.monospaced())
                                .textSelection(.enabled)
                                .padding(16)
                        }
                    }
                } else {
                    ContentUnavailableView(
                        output.isValid ? "Unable to create preview" : "Check the name prefix",
                        systemImage: "exclamationmark.triangle",
                        description: output.isValid
                            ? nil
                            : Text("Use 1–40 English letters or digits, starting with a letter.")
                    )
                }
            }
            .frame(maxWidth: .infinity, minHeight: 175, maxHeight: .infinity)
            .background(.background.secondary, in: .rect(cornerRadius: 12))
            .clipShape(.rect(cornerRadius: 12))
            if let failure {
                Label(failure, systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.red)
            } else if snippet != nil {
                guidance.foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            HStack {
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Spacer()
                if let snippet {
                    CopyButton(value: snippet.text) { status in
                        Label(
                            status ?? snippet.title,
                            systemImage: "doc.on.doc")
                    }
                    .help(
                        format == .catalog
                            ? "Copy SwiftUI properties that use these named assets."
                            : "Copy the displayed code.")
                }
                Button(format == .catalog ? "Choose Folder…" : "Save As…") {
                    Task { await save(output) }
                }
                .keyboardShortcut(.defaultAction)
                .disabled(snippet == nil)
            }
        }
        .onChange(of: prefix) { failure = nil }
        .onChange(of: format) { failure = nil }
    }

    private var guidance: Text {
        switch format {
        case .catalog:
            Text(
                "The copied SwiftUI references require this catalog in your app target. For code alone, choose Standalone SwiftUI."
            )
        case .swift:
            useTheme
                ? Text("Adapts to the color scheme on iOS 17+ and macOS 14+. No assets required.")
                : Text("Five sRGB colors in palette order. No assets required.")
        case .css:
            useTheme
                ? Text("Dark mode overrides the same variables with `prefers-color-scheme`.")
                : Text("Five CSS custom properties in palette order.")
        case .json:
            useTheme
                ? Text("Matching sRGB color tokens grouped by light and dark appearance.")
                : Text("Five named sRGB color tokens with components and hex values.")
        }
    }

    private func save(_ output: PaletteExport) async {
        let panel: NSSavePanel
        if output.format == .catalog {
            let folder = NSOpenPanel()
            folder.canChooseDirectories = true
            folder.canChooseFiles = false
            folder.canCreateDirectories = true
            folder.prompt = "Create Catalog"
            folder.message = "Choose a folder for \(output.filename). Existing catalogs are never replaced."
            panel = folder
        } else {
            panel = NSSavePanel()
            panel.nameFieldStringValue = output.filename
            if let type = UTType(filenameExtension: output.format.fileExtension) {
                panel.allowedContentTypes = [type]
            }
        }
        guard let window = NSApp.keyWindow, await panel.beginSheetModal(for: window) == .OK,
            let url = panel.url
        else { return }
        do {
            if output.format == .catalog {
                try output.writeCatalog(in: url)
            } else {
                try output.render().write(to: url, atomically: true, encoding: .utf8)
            }
            dismiss()
        } catch CocoaError.fileWriteFileExists where output.format == .catalog {
            failure = "\(output.filename) already exists. Change the prefix or choose another folder."
        } catch {
            failure = error.localizedDescription
        }
    }
}

#Preview("Export") {
    ExportSheet(system: DesignSystem(palette: .sample))
}
