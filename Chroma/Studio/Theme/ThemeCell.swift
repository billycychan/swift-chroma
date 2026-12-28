import ChromaCore
import SwiftUI

struct ThemeCell: View {
    let model: StudioModel
    let role: ThemeRole
    let dark: Bool
    @State private var targeted = false
    @State private var hovering = false

    var body: some View {
        let color = model.theme[role, dark: dark]
        let ratio = model.theme.textContrast(role, dark: dark)
        RoleButton(model: model, role: role, dark: dark) {
            HStack(spacing: 9) {
                RoundedRectangle(cornerRadius: 6).fill(color.display).stroke(.primary.opacity(0.12))
                    .frame(width: 26, height: 22)
                Text(color.hex).monospaced()
                Spacer(minLength: 0)
                if role == role.inkRole {
                    ContrastValue(ratio: ratio)
                }
            }
            .padding(.horizontal, 6).frame(height: 32)
            .background(.primary.opacity(hovering ? 0.08 : 0.035), in: .rect(cornerRadius: 9))
            .overlay {
                if targeted {
                    RoundedRectangle(cornerRadius: 9).strokeBorder(.tint, lineWidth: 2)
                }
            }
        }
        .onHover { hovering = $0 }
        .dropDestination(for: String.self, isEnabled: true) { items, _ in
            guard let text = items.first, let color = RGB(userInput: text) else { return }
            model.inspectThemeRole(role, dark: dark)
            model.setColor(color, for: role, dark: dark)
        }
        .onDropSessionUpdated { session in
            targeted = session.phase == .entering || session.phase == .active
        }
        .accessibilityValue(role == role.inkRole ? (ratio >= 4.5 ? "Passes AA" : "Fails AA") : "")
    }
}
