import ChromaCore
import SwiftUI

struct SavedPalettePreview: View {
    let palette: Palette
    let theme: InterfaceTheme

    init(palette: Palette, theme: InterfaceTheme?) {
        self.palette = palette
        self.theme = theme ?? InterfaceTheme(palette: palette)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(palette.colors.indices, id: \.self) { index in
                    palette.colors[index].display
                }
            }
            .frame(height: 56)
            HStack(spacing: 0) {
                ForEach([false, true], id: \.self) { dark in
                    HStack(spacing: 6) {
                        Image(systemName: dark ? "moon.fill" : "sun.max.fill")
                            .font(.caption)
                        Text(verbatim: "Aa")
                            .font(.system(.headline, design: .rounded))
                        Spacer(minLength: 0)
                        Image(systemName: "checkmark")
                            .font(.caption.bold())
                            .foregroundStyle(theme[.onAccent, dark: dark].display)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .background(theme[.accent, dark: dark].display, in: .capsule)
                    }
                    .foregroundStyle(theme[.primaryText, dark: dark].display)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(theme[.surface, dark: dark].display, in: .rect(cornerRadius: 8))
                    .padding(8)
                    .background(theme[.background, dark: dark].display)
                }
            }
        }
        .clipShape(.rect(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12).strokeBorder(.primary.opacity(0.12))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Palette with light and dark previews")
        .accessibilityValue(palette.colors.map(\.hex).joined(separator: ", "))
    }
}
