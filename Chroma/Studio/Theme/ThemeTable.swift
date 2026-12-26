import ChromaCore
import SwiftUI

struct ThemeTable: View {
    let model: StudioModel
    let export: () -> Void

    private var failures: Int {
        var count = 0
        for dark in [false, true] {
            for role in [ThemeRole.background, .surface, .accent]
            where model.theme.textContrast(role, dark: dark) < 4.5 {
                count += 1
            }
        }
        return count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Text("Interface colors").font(.title2.bold())
                Label(
                    "Sample AA  \(6 - failures)/6",
                    systemImage: failures == 0 ? "checkmark.circle.fill" : "exclamationmark.triangle.fill"
                )
                .foregroundStyle(failures == 0 ? .green : .orange)
                .font(.callout.weight(.semibold))
                .accessibilityLabel("\(6 - failures) of 6 text pairs pass AA")
                .help("Normal text on background, surface and accent in both appearances")
                Spacer()
                Button("Reset", systemImage: "arrow.counterclockwise", action: model.resetTheme)
                    .disabled(model.system == DesignSystem(foundations: model.system.foundations))
                    .help("Restore all interface colors from the current palette")
                Button("Export", systemImage: "square.and.arrow.up", action: export)
                    .help("Export to Xcode, SwiftUI, CSS or JSON")
            }
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Text("Role").frame(width: 132, alignment: .leading)
                    ForEach([false, true], id: \.self) { dark in
                        Label(dark ? "Dark" : "Light", systemImage: dark ? "moon.fill" : "sun.max.fill")
                            .padding(.leading, 6)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .font(.callout.weight(.medium)).foregroundStyle(.secondary)
                .padding(.vertical, 9)
                .padding(.horizontal, 14)
                .background(.primary.opacity(0.035))
                ForEach(ThemeRole.allCases, id: \.self) { role in
                    Divider()
                    HStack(spacing: 12) {
                        HStack(spacing: 8) {
                            Image(systemName: role.symbol).foregroundStyle(.secondary).frame(width: 17)
                            Text(role.title).fontWeight(.medium)
                        }.frame(width: 132, alignment: .leading)
                        ThemeCell(model: model, role: role, dark: false)
                        ThemeCell(model: model, role: role, dark: true)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 4)
                }
            }
            .background(.background, in: .rect(cornerRadius: 15))
            .clipShape(.rect(cornerRadius: 15))
            .overlay {
                RoundedRectangle(cornerRadius: 15).strokeBorder(.primary.opacity(0.11)).allowsHitTesting(
                    false)
            }
        }
    }
}
