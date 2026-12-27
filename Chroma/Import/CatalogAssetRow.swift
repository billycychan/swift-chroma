import ChromaCore
import SwiftUI

struct CatalogAssetRow: View {
    let asset: CatalogAsset
    let duplicate: String?
    let system: DesignSystem
    let choice: Token?
    let conflicts: Set<Token>
    let select: (Token?) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(verbatim: asset.id).font(.headline).lineLimit(1)
                    .truncationMode(.middle).help(asset.id)
                Spacer()
                if asset.issue == nil {
                    if let basis = asset.basis(for: choice) {
                        Text(basis.rawValue).font(.callout)
                            .foregroundStyle(basis == .alias ? Color.orange : .secondary)
                    }
                    Menu {
                        Button("Skip") { select(nil) }
                        Divider()
                        ForEach(Self.groups, id: \.self) { group in
                            Menu(group.capitalized) {
                                ForEach(Token.allCases.filter { $0.group == group }, id: \.self) { token in
                                    Button {
                                        select(token)
                                    } label: {
                                        if choice == token {
                                            Label(token.title, systemImage: "checkmark")
                                        } else {
                                            Text(token.title)
                                        }
                                    }
                                }
                            }
                        }
                    } label: {
                        Text(choice?.rawValue ?? "Skip")
                    }
                    .frame(width: 222)
                    .accessibilityLabel("Destination for \(asset.id)")
                    .accessibilityValue(choice?.rawValue ?? "Skip")
                }
            }
            if let issue = asset.issue {
                Label(issue, systemImage: "nosign").foregroundStyle(.secondary)
            } else {
                HStack(spacing: 12) {
                    ForEach(Appearance.allCases, id: \.self) { slot in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(Self.name(slot)).font(.caption).foregroundStyle(.secondary)
                            switch asset.variants[slot] {
                            case .color(let color):
                                HStack {
                                    RoundedRectangle(cornerRadius: 4).fill(color.display).stroke(.quaternary)
                                        .frame(width: 21, height: 18)
                                    Text(color.hex).monospaced()
                                }
                            case .system:
                                Label("System", systemImage: "gear")
                            case nil:
                                Text("Missing").foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityElement(children: .combine)
                    }
                }
                if let duplicate {
                    Label("Same variants as \(duplicate)", systemImage: "square.on.square")
                        .lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary)
                }
                if let choice {
                    if conflicts.contains(choice) {
                        Label(
                            "Choose one source for \(choice.rawValue).",
                            systemImage: "exclamationmark.triangle"
                        )
                        .foregroundStyle(.orange)
                    } else if asset.variants.values.contains(.system) && !system.supportsSystem(choice) {
                        Label(
                            "Choose a token that supports system colors.",
                            systemImage: "exclamationmark.triangle"
                        )
                        .foregroundStyle(.orange)
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }

    private static let groups = Set(Token.allCases.map(\.group)).sorted()

    static func name(_ appearance: Appearance) -> String {
        switch appearance {
        case .light: "Any / Light"
        case .dark: "Dark"
        case .lightHigh: "Light · Increased"
        case .darkHigh: "Dark · Increased"
        }
    }
}
