import ChromaCore
import SwiftUI

extension ThemeRole {
    var title: String {
        switch self {
        case .background: "Background"
        case .surface: "Surface"
        case .primaryText: "Primary text"
        case .accent: "Accent"
        case .onAccent: "On accent"
        }
    }

    var symbol: String {
        switch self {
        case .background: "rectangle"
        case .surface: "square.stack.3d.up"
        case .primaryText: "textformat"
        case .accent: "paintbrush.pointed"
        case .onAccent: "character.square"
        }
    }

    var inkRole: Self {
        self == .accent || self == .onAccent ? .onAccent : .primaryText
    }
}

/// Every editable region in the phone uses the same controls as its table cell.
struct RoleButton<Content: View>: View {
    let model: StudioModel
    let role: ThemeRole
    let dark: Bool
    @ContentBuilder let label: () -> Content
    @State private var editing = false

    var body: some View {
        Button {
            model.cancel()
            model.inspectThemeRole(role, dark: dark)
            editing = true
        } label: {
            label().contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            "Edit \(dark ? "dark" : "light") \(role.title), \(model.theme[role, dark: dark].hex)"
        )
        .help("Edit \(role.title.lowercased()) in \(dark ? "Dark" : "Light") Mode")
        .popover(isPresented: $editing) {
            RoleEditor(model: model, role: role, dark: dark)
        }
    }
}
