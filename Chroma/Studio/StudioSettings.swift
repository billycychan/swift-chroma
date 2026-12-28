import ChromaCore
import ChromaIntelligence
import SwiftUI

struct StudioSettings: View {
    let provider: any PaletteIntentProvider
    private enum Pane: String { case general, workspace, previews, output }
    @AppStorage("settings.pane") private var pane = Pane.general

    var body: some View {
        TabView(selection: $pane) {
            Tab("General", systemImage: "gearshape", value: .general) {
                GeneralSettings(provider: provider)
            }
            Tab("Workspace", systemImage: "macwindow", value: .workspace) {
                StudioAppearanceControls()
            }
            Tab("Previews", systemImage: "rectangle.split.2x1", value: .previews) {
                PreviewSettings()
            }
            Tab("Copy & Export", systemImage: "doc.on.clipboard", value: .output) {
                OutputSettings()
            }
        }
        .frame(width: 530, height: 505)
    }
}

struct SettingsForm<Content: View>: View {
    let isDefault: Bool
    let reset: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            Form { content() }.formStyle(.grouped)
            Divider()
            HStack {
                Spacer()
                Button("Restore Defaults", action: reset)
                    .disabled(isDefault)
                    .help("Restore only the settings in this pane")
                    .accessibilityHint("Restores only this pane")
            }.padding(.horizontal, 20).padding(.vertical, 12)
        }
    }
}

func settingsPicker<T: RawRepresentable & CaseIterable & Hashable>(
    _ title: LocalizedStringKey, _ selection: Binding<T>
) -> some View where T.RawValue == String {
    Picker(title, selection: selection) {
        ForEach(Array(T.allCases), id: \.self) { value in Text(value.rawValue).tag(value) }
    }
}

private struct GeneralSettings: View {
    let provider: any PaletteIntentProvider
    @Environment(\.scenePhase) private var phase
    @State private var availability: IntelligenceAvailability?
    @AppStorage("studio.scheme") private var scheme = StudioScheme.system
    @AppStorage("library.order") private var order = LibraryOrder.newest

    var body: some View {
        SettingsForm(isDefault: scheme == .system && order == .newest) {
            scheme = .system
            order = .newest
        } content: {
            Section {
                settingsPicker("Appearance", $scheme).pickerStyle(.segmented).fixedSize()
            } footer: {
                Text("Changes Chroma’s windows. Preview colors stay independent.")
            }
            Section("Library") {
                settingsPicker("Sort snapshots by", $order)
            }
            Section {
                LabeledContent("Apple Intelligence", value: status)
            } header: {
                Text("On This Mac")
            } footer: {
                Text(
                    "Chroma processes palette prompts on this Mac. Generate works without Apple Intelligence."
                )
            }
        }
        .onAppear { availability = provider.availability }
        .onChange(of: phase) { if phase == .active { availability = provider.availability } }
    }

    private var status: String {
        switch availability {
        case nil: "Checking…"
        case .available: "Available"
        case .unavailable(.disabled): "Off in System Settings"
        case .unavailable(.preparing): "Preparing…"
        case .unavailable(.unsupportedDevice): "Unsupported on this Mac"
        case .unavailable(.unsupportedLanguage): "Unsupported language"
        case .unavailable(.unknown): "Unavailable"
        }
    }
}

private struct PreviewSettings: View {
    private var launch = PreviewDefaults()
    @AppStorage("gallery.spacing") private var spacing = GallerySpacing.standard

    var body: some View {
        SettingsForm(isDefault: launch.isDefault && spacing == .standard) {
            launch.reset()
            spacing = .standard
        } content: {
            Section("At Launch") {
                settingsPicker("Canvas", launch.$canvas)
                Picker("Preview appearance", selection: launch.$dark) {
                    Text("Light").tag(false)
                    Text("Dark").tag(true)
                }
                Toggle("Compare light and dark", isOn: launch.$compare)
                Toggle("Increase preview contrast", isOn: launch.$high)
            }
            Section("Summit at Launch") {
                Picker("Device", selection: launch.$desktop) {
                    Text("iPhone").tag(false)
                    Text("Mac").tag(true)
                }
                settingsPicker("Screen", launch.$screen)
            }
            Section("Gallery · Live") {
                settingsPicker("Card width", $spacing)
            }
        }
    }
}

private struct OutputSettings: View {
    private var copy = CopyPreferences()
    private var snippet = SnippetDefaults()
    @State private var draft: String?
    @FocusState private var editing: Bool
    private let color = Palette.sample.colors[2]

    var body: some View {
        let prefix = draft ?? snippet.prefix
        let valid = PaletteExport.validPrefix(prefix)
        let sample = copy.value(color)
        SettingsForm(isDefault: copy.format == .hex && !copy.lowercase && snippet.isDefault && valid) {
            draft = nil
            copy.format = .hex
            copy.lowercase = false
            snippet.reset()
        } content: {
            Section("Quick Copy  ⇧⌘C") {
                settingsPicker("Copy as", copy.$format).pickerStyle(.segmented).fixedSize()
                Toggle("Lowercase hex letters", isOn: copy.$lowercase).disabled(copy.format != .hex)
                HStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 6).fill(color.display).frame(width: 30, height: 30)
                        .accessibilityHidden(true)
                    Text(verbatim: sample).font(.callout.monospaced()).textSelection(.enabled)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    CopyButton(value: sample) { status in Text(status ?? "Copy Sample") }
                }
            }
            Section {
                settingsPicker("Content", snippet.$scope)
                settingsPicker("Format", snippet.$format)
                TextField(
                    "Name prefix",
                    text: Binding(
                        get: { prefix },
                        set: { value in
                            draft = value
                            snippet.prefix = value
                        })
                ).focused($editing)
                    .onSubmit { if valid { editing = false } }
                    .onChange(of: editing) { if !editing { draft = nil } }
                    .onDisappear { draft = nil }
            } header: {
                Text("New Snippets")
            } footer: {
                if valid {
                    Text(verbatim: prefix + "." + snippet.format.fileExtension).font(.callout.monospaced())
                } else {
                    Label(
                        "Use 1–40 letters and digits, starting with A–Z or a–z. Keeping “\(snippet.prefix)”.",
                        systemImage: "exclamationmark.triangle")
                }
            }
        }
    }
}
