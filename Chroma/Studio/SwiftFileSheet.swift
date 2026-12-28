import ChromaCore
import SwiftUI
import UniformTypeIdentifiers

struct SwiftFileSheet: View {
    let model: StudioModel
    let location: SwiftFileLocation?
    private let system: DesignSystem
    @State private var selection: SwiftSelection
    @State private var remember = false
    @State private var sourceVisible = false
    @State private var reviewing = false
    @State private var saving = false
    @State private var saved: URL?
    @State private var failure: String?
    @Environment(\.dismiss) private var dismiss

    init(model: StudioModel, including color: SwiftColor) {
        let file = model.swiftFile
        let initial = file?.record.selection.including(color) ?? SwiftSelection(focusing: color)
        self.init(model: model, location: file, initial: initial)
    }

    init(model: StudioModel, location: SwiftFileLocation? = nil, initial: SwiftSelection? = nil) {
        self.model = model
        self.location = location
        system = model.system
        _selection = State(
            initialValue: initial ?? location?.record.selection
                ?? SwiftSelection(focusing: model.exportFocus))
        _reviewing = State(initialValue: location != nil && initial == nil)
    }

    private var output: SwiftColors { SwiftColors(system: system, selection: selection) }

    var body: some View {
        let source = try? output.source()
        VStack(spacing: 0) {
            if let saved {
                success(saved)
            } else if reviewing, let location, let source {
                review(location, source: source)
            } else {
                HStack(spacing: 0) {
                    SwiftColorPicker(system: system, appearance: model.appearance, selection: $selection)
                    Divider()
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("Use in Xcode").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                            Spacer()
                            Picker("Preview", selection: $sourceVisible) {
                                Text("Colors").tag(false)
                                Text("Swift").tag(true)
                            }.pickerStyle(.segmented).labelsHidden().fixedSize()
                        }
                        LabeledContent("Name prefix") {
                            TextField("App", text: $selection.prefix)
                                .labelsHidden().textFieldStyle(.roundedBorder).autocorrectionDisabled()
                                .frame(width: 120)
                            Text(location?.url.lastPathComponent ?? "\(selection.prefix)Colors.swift")
                                .foregroundStyle(.secondary)
                                .lineLimit(1).truncationMode(.middle)
                        }
                        if let issue = selection.issue {
                            ContentUnavailableView(
                                selection.colors.isEmpty ? "Choose your colors" : "Check the name prefix",
                                systemImage: "swatchpalette", description: Text(issue))
                        } else if sourceVisible, let source {
                            ScrollView([.horizontal, .vertical]) {
                                Text(verbatim: source).font(.callout.monospaced()).textSelection(.enabled)
                                    .padding(12)
                            }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                                .background(.background.secondary, in: .rect(cornerRadius: 10))
                        } else {
                            colorPreview
                        }
                        if location == nil {
                            Toggle("Remember this Swift file on this Mac", isOn: $remember)
                                .help(
                                    "Review future updates from the toolbar. Chroma never writes on its own.")
                        }
                    }.padding(20).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
                Divider()
                HStack {
                    Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                    Spacer()
                    if let source {
                        CopyButton(value: source) { status in
                            Label(status ?? "Copy Swift", systemImage: "doc.on.doc")
                        }
                    }
                    Button(location == nil ? "Save Swift File…" : "Review Changes") {
                        if location != nil {
                            reviewing = true
                        } else if let source {
                            save(source, updating: nil)
                        }
                    }.keyboardShortcut(.defaultAction).disabled(source == nil)
                }.padding(16)
            }
        }
        .frame(minWidth: 690, idealWidth: 760, minHeight: 450, idealHeight: 590)
        .disabled(saving)
        .interactiveDismissDisabled(saving)
        .alert(
            saved == nil ? "Couldn’t save Swift file" : "File saved for this session",
            isPresented: Binding(
                get: { failure != nil }, set: { if !$0 { failure = nil } }
            )
        ) {
            Button("OK") { failure = nil }
        } message: {
            Text(failure ?? "")
        }
    }

    private var colorPreview: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("\(selection.colors.count) selected").font(.headline)
                Spacer()
                if selection.hasPrimary {
                    Text("Primary button").font(.callout).foregroundStyle(.secondary)
                }
            }
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    if selection.hasPrimary {
                        HStack {
                            ForEach([Appearance.light, .dark], id: \.self) { mode in
                                ActionColorSample(
                                    title: mode.title, fill: system[.actionPrimary, mode],
                                    ink: system[.actionOnPrimary, mode])
                            }
                        }.padding(.vertical, 5)
                    }
                    ForEach(selection.ordered, id: \.self) { color in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                CopyButton(value: selection.accessor(color)) { status in
                                    Label(status ?? selection.accessor(color), systemImage: "doc.on.doc")
                                        .font(.callout.monospaced())
                                }.buttonStyle(.link).help("Copy SwiftUI reference")
                                Spacer()
                                Button("Remove \(color.title)", systemImage: "minus.circle") {
                                    selection.colors.remove(color)
                                }.labelStyle(.iconOnly).buttonStyle(.borderless).help("Remove \(color.title)")
                            }
                            if case .swatch(let family) = color {
                                let rgb = system.foundations[family]
                                HStack {
                                    ColorChip(color: rgb)
                                    Text(rgb.hex).font(.callout.monospaced())
                                    Text("Fixed sRGB").foregroundStyle(.secondary)
                                }
                            } else {
                                HStack(spacing: 4) {
                                    ForEach(Appearance.allCases, id: \.self) { mode in
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(mode.title).font(.caption).foregroundStyle(.secondary)
                                            HStack(spacing: 4) {
                                                switch color.value(in: system, mode: mode) {
                                                case .color(let rgb):
                                                    ColorChip(color: rgb)
                                                    Text(rgb.hex).font(.caption.monospaced())
                                                case .system:
                                                    Label("System", systemImage: "macwindow").font(.caption)
                                                }
                                            }
                                        }.frame(maxWidth: .infinity, alignment: .leading)
                                            .accessibilityElement(children: .combine)
                                    }
                                }
                            }
                            if let label = color.companion {
                                if selection.colors.contains(label) {
                                    Label("Includes \(label.title) for the foreground.", systemImage: "link")
                                        .font(.caption).foregroundStyle(.secondary)
                                } else {
                                    Button("Include \(label.title) for the foreground") {
                                        selection.select(label)
                                    }
                                    .buttonStyle(.link).font(.callout)
                                }
                            }
                        }.padding(12).background(.background.secondary, in: .rect(cornerRadius: 10))
                    }
                }
            }
            Text(
                selection.colors.isSubset(of: SwiftColor.swatches)
                    ? "Palette colors keep the same values in every appearance."
                    : "Add one Swift file to your target. System colors resolve in your app."
            )
            .font(.callout).foregroundStyle(.secondary)
        }
    }

    private func review(_ file: SwiftFileLocation, source: String) -> some View {
        let current = SwiftFileRecord(output: output, source: source)
        let changes = current.changes(from: file.record)
        let unchanged = current.digest == file.record.digest
        return VStack(alignment: .leading, spacing: 14) {
            Text("Review Changes").font(.title2.bold())
            Label(file.url.path, systemImage: "doc").foregroundStyle(.secondary)
                .lineLimit(1).truncationMode(.head).help(file.url.path)
            if changes.isEmpty {
                ContentUnavailableView(
                    unchanged ? "No new changes" : "Generated code changed",
                    systemImage: unchanged ? "checkmark.circle" : "chevron.left.forwardslash.chevron.right",
                    description: Text(
                        unchanged
                            ? "Your selection matches the last export."
                            : "The color values match. Review the Swift source before updating."))
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        if selection.hasPrimary {
                            ForEach(Appearance.allCases, id: \.self) { mode in
                                if let fill = file.record.value(.actionPrimary, in: mode),
                                    let ink = file.record.value(.actionOnPrimary, in: mode),
                                    fill != system[.actionPrimary, mode]
                                        || ink != system[.actionOnPrimary, mode]
                                {
                                    HStack {
                                        ActionColorSample(title: "File · \(mode.title)", fill: fill, ink: ink)
                                        Image(systemName: "arrow.right").foregroundStyle(.secondary)
                                        ActionColorSample(
                                            title: "Draft · \(mode.title)",
                                            fill: system[.actionPrimary, mode],
                                            ink: system[.actionOnPrimary, mode])
                                    }.padding(.vertical, 6)
                                }
                            }
                        }
                        ForEach(changes) { change in
                            VStack(alignment: .leading, spacing: 5) {
                                Text(change.id.title).font(.headline)
                                ForEach(change.details, id: \.self) { detail in
                                    Text(detail).font(.callout.monospaced()).textSelection(.enabled)
                                }
                            }.padding(12).frame(maxWidth: .infinity, alignment: .leading)
                                .background(.background.secondary, in: .rect(cornerRadius: 10))
                        }
                    }
                }
            }
            if !unchanged {
                let breaksReferences =
                    selection.prefix != file.record.selection.prefix
                    || !file.record.selection.colors.isSubset(of: selection.colors)
                if breaksReferences {
                    Label(
                        "Update any uses of removed or renamed colors in Xcode.",
                        systemImage: "exclamationmark.triangle"
                    )
                    .font(.callout)
                } else {
                    Text("Updating replaces the generated file. Keep custom code in a separate extension.")
                        .font(.callout).foregroundStyle(.secondary)
                }
            }
            HStack {
                Button("Edit Selection") { reviewing = false }
                Button("Save As…") { save(source, updating: nil) }
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                let reconnect = file.bookmark != nil && model.swiftFile?.url != file.url
                Button(unchanged ? (reconnect ? "Use This File" : "Done") : "Update File") {
                    if unchanged {
                        if reconnect {
                            model.sessionFile = nil
                            model.options.swiftFileID = file.bookmark?.id
                        }
                        dismiss()
                    } else {
                        save(source, updating: file)
                    }
                }.keyboardShortcut(.defaultAction)
            }
        }.padding(20)
    }

    private func success(_ url: URL) -> some View {
        let example = selection.example
        return VStack(alignment: .leading, spacing: 16) {
            Label(url.lastPathComponent, systemImage: "checkmark.circle.fill").font(.title2.bold())
            Text(
                url == location?.url
                    ? "Rebuild your app to see the updated colors."
                    : "Include this file in your app target, then use the colors directly in SwiftUI.")
            ScrollView([.horizontal, .vertical]) {
                Text(example).font(.body.monospaced()).textSelection(.enabled).padding()
            }.frame(maxWidth: .infinity, maxHeight: 210, alignment: .topLeading)
                .background(.background.secondary, in: .rect(cornerRadius: 10))
            HStack {
                Button("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([url]) }
                CopyButton(value: example) { status in Text(status ?? "Copy Example") }
                Spacer()
                Button("Done") { dismiss() }.keyboardShortcut(.defaultAction)
            }
        }.padding(28)
    }

    private func save(_ source: String, updating file: SwiftFileLocation?) {
        guard !saving else { return }
        saving = true
        Task {
            defer { saving = false }
            do {
                let access = try file?.bookmark.map(model.packages.open)
                defer { withExtendedLifetime(access) {} }
                let url: URL
                if let file {
                    url = access?.folder ?? file.url
                } else {
                    let panel = NSSavePanel()
                    panel.allowedContentTypes = [.swiftSource]
                    panel.nameFieldStringValue = selection.prefix + "Colors.swift"
                    panel.message = "Save a new file, then add it to your app target in Xcode."
                    guard let window = NSApp.keyWindow, await panel.beginSheetModal(for: window) == .OK,
                        let chosen = panel.url
                    else { return }
                    url = chosen
                }
                try await SwiftFileRecord.write(source, to: url, replacing: file?.record)
                let record = SwiftFileRecord(output: output, source: source)
                model.sessionFile = SwiftFileLocation(url: url, record: record, bookmark: nil)
                model.options.swiftFileID = nil
                saved = url
                if file?.bookmark != nil || (location == nil && remember) {
                    do {
                        model.options.swiftFileID = try model.packages.remember(
                            url, replacing: file?.bookmark?.id, swiftFile: record)
                        model.sessionFile = nil
                    } catch {
                        failure = "Chroma couldn’t remember this file. \(error.localizedDescription)"
                    }
                }
                AccessibilityNotification.Announcement("Saved \(url.lastPathComponent)").post()
            } catch CocoaError.fileWriteFileExists {
                failure = "Choose a new filename. Chroma only updates files through Review Changes."
            } catch { failure = error.localizedDescription }
        }
    }
}
