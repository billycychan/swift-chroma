import SwiftUI

struct SavePaletteSheet: View {
    let library: PaletteLibrary
    let onSave: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var entry: SavedPalette
    @State private var errorMessage: String?
    @FocusState private var naming: Bool

    init(library: PaletteLibrary, entry: SavedPalette, onSave: @escaping (String) -> Void = { _ in }) {
        self.library = library
        _entry = State(initialValue: entry)
        self.onSave = onSave
    }

    private var name: String {
        entry.name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        let editing = library.items.contains { $0.id == entry.id }
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(editing ? "Edit details" : "Save Snapshot")
                    .font(.system(.title, design: .rounded, weight: .bold))
                Spacer()
                Toggle("Favorite", systemImage: entry.favorite ? "star.fill" : "star", isOn: $entry.favorite)
                    .toggleStyle(.button)
            }
            if let palette = entry.palette {
                SavedPalettePreview(palette: palette, theme: entry.theme)
            }
            Grid(alignment: .leading, verticalSpacing: 12) {
                GridRow {
                    Text("Name")
                    TextField("Project name", text: $entry.name)
                        .focused($naming)
                }
                GridRow {
                    Text("Collection")
                    HStack {
                        TextField("Optional", text: $entry.collection)
                            .accessibilityLabel("Collection")
                        let groups = Set(library.items.map(\.collection)).subtracting([""]).sorted()
                        if !groups.isEmpty {
                            Menu("Choose a collection", systemImage: "folder") {
                                ForEach(groups, id: \.self) { group in
                                    Button(group) { entry.collection = group }
                                }
                                Divider()
                                Button("Unfiled") { entry.collection = "" }
                            }
                            .labelStyle(.iconOnly)
                            .fixedSize()
                            .help("Choose a collection")
                        }
                    }
                }
            }
            .textFieldStyle(.roundedBorder)
            .controlSize(.large)
            if let message = library.loadError ?? errorMessage {
                Text(message).foregroundStyle(.red).textSelection(.enabled)
                if library.loadError != nil {
                    Button("Reload Library", action: library.read)
                }
            } else if !editing {
                Label(
                    "Creates a new local snapshot, even if the name matches an earlier one.",
                    systemImage: "internaldrive"
                )
                .foregroundStyle(.secondary)
            }
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button(editing ? "Save Details" : "Save Snapshot", action: save)
                    .keyboardShortcut(.defaultAction)
                    .disabled(name.isEmpty || library.loadError != nil)
            }
        }
        .padding(24)
        .frame(width: 420)
        .onAppear { naming = true }
    }

    private func save() {
        do {
            let editing = library.items.contains { $0.id == entry.id }
            try library.save(entry)
            AccessibilityNotification.Announcement(editing ? "Details saved" : "Snapshot saved, \(name)")
                .post()
            onSave(name)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
