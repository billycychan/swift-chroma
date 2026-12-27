import AppKit
import ChromaCore
import SwiftUI
import UniformTypeIdentifiers

struct ExportSheet: View {
    let palette: Palette
    let theme: InterfaceTheme
    @State private var useTheme = true
    @State private var format = PaletteExport.Format.catalog
    @State private var prefix = "Chroma"
    @State private var failure: String?
    @Environment(\.dismiss) private var dismiss

    init(palette: Palette, theme: InterfaceTheme? = nil) {
        self.palette = palette
        self.theme = theme ?? InterfaceTheme(palette: palette)
    }

    private var export: PaletteExport {
        if useTheme {
            PaletteExport(theme: theme, format: format, prefix: prefix)
        } else {
            PaletteExport(palette: palette, format: format, prefix: prefix)
        }
    }

    var body: some View {
        let output = export
        let preview = try? output.render()
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Export Snippet").font(.title2.bold())
                Spacer()
                Picker("Colors", selection: $useTheme) {
                    Text("Theme").tag(true)
                    Text("Palette").tag(false)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
            }
            if let notice = output.scopeNotice {
                Label(notice, systemImage: "info.circle")
                    .font(.callout).fixedSize(horizontal: false, vertical: true)
            }
            Picker("Format", selection: $format) {
                ForEach(PaletteExport.Format.allCases, id: \.self) { type in
                    Text(type.rawValue).tag(type)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            HStack {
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
                if let preview {
                    if format == .catalog {
                        CatalogPreview(output: output)
                    } else {
                        ScrollView([.horizontal, .vertical]) {
                            Text(verbatim: preview)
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
            } else if preview != nil {
                guidance.foregroundStyle(.secondary)
            }
            HStack {
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Spacer()
                if let copyValue = format == .catalog ? try? output.swiftSource() : preview {
                    CopyButton(value: copyValue) { status in
                        Label(
                            status ?? (format == .catalog ? "Copy SwiftUI" : "Copy Code"),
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
                .disabled(preview == nil)
            }
        }
        .padding(24)
        .frame(minWidth: 530, idealWidth: 616, minHeight: 456, idealHeight: 510)
        .onChange(of: prefix) { failure = nil }
        .onChange(of: format) { failure = nil }
        .onChange(of: useTheme) { failure = nil }
    }

    private var guidance: Text {
        switch format {
        case .catalog:
            Text(
                "Add the catalog to your app target in Xcode. Copy SwiftUI gives you matching color properties."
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
    ExportSheet(palette: .sample)
}
