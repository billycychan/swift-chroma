import AppKit
import ChromaCore
import SwiftUI
import UniformTypeIdentifiers

struct ExportSheet: View {
    let palette: Palette
    @State private var format = PaletteExport.Format.css
    @State private var prefix = "Chroma"
    @State private var failure: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let output = PaletteExport(palette: palette, format: format, prefix: prefix)
        let preview = try? output.render()
        VStack(alignment: .leading, spacing: 16) {
            Text("Export palette").font(.title2.bold())
            HStack(spacing: 0) {
                ForEach(palette.colors.indices, id: \.self) { i in
                    palette.colors[i].display
                }
            }.frame(height: 54).clipShape(.rect(cornerRadius: 10))
            Picker("Format", selection: $format) {
                ForEach(PaletteExport.Format.allCases, id: \.self) { type in
                    Text(type.rawValue).tag(type)
                }
            }.pickerStyle(.segmented).labelsHidden()
            HStack {
                Text("Name prefix")
                TextField("Chroma", text: $prefix)
            }
            ScrollView([.horizontal, .vertical]) {
                Text(preview ?? "Unable to generate output.").font(.body.monospaced()).textSelection(.enabled)
                    .padding(14)
            }
            .frame(maxWidth: .infinity, minHeight: 210, alignment: .topLeading)
            .background(.quaternary, in: .rect(cornerRadius: 12))
            if !output.isValid {
                Text("Use 1–40 letters or digits, starting with an English letter.").foregroundStyle(.red)
            } else if let failure {
                Text(failure).foregroundStyle(.red)
            } else if format == .catalog {
                Text("Choose a parent folder. Existing catalogs are never replaced.").foregroundStyle(
                    .secondary)
            }
            HStack {
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Spacer()
                if format != .catalog, let preview {
                    CopyButton(value: preview) { status in
                        Label(status ?? "Copy Code", systemImage: "doc.on.doc")
                    }.disabled(!output.isValid)
                }
                Button(format == .catalog ? "Choose Folder…" : "Save As…") {
                    save(output)
                }.keyboardShortcut(.defaultAction).disabled(!output.isValid || preview == nil)
            }
        }
        .padding(24).frame(width: 600, height: 510)
        .onChange(of: prefix) { failure = nil }
        .onChange(of: format) { failure = nil }
    }

    private func save(_ output: PaletteExport) {
        do {
            if output.format == .catalog {
                let panel = NSOpenPanel()
                panel.canChooseDirectories = true
                panel.canChooseFiles = false
                panel.canCreateDirectories = true
                panel.prompt = "Create Catalog"
                guard panel.runModal() == .OK, let url = panel.url else { return }
                try output.writeCatalog(in: url)
            } else {
                let panel = NSSavePanel()
                panel.nameFieldStringValue = output.filename
                if let type = UTType(filenameExtension: output.format.fileExtension) {
                    panel.allowedContentTypes = [type]
                }
                guard panel.runModal() == .OK, let url = panel.url else { return }
                try output.render().write(to: url, atomically: true, encoding: .utf8)
            }
            dismiss()
        } catch {
            failure = error.localizedDescription
        }
    }
}

#Preview("Export") {
    ExportSheet(palette: .sample)
}
