import ChromaCore
import SwiftUI

struct SystemChange: Identifiable {
    let token: Token
    let mode: Appearance
    let before: TokenValue
    let after: TokenValue
    let pinned: Bool
    var id: String { token.rawValue + "." + mode.rawValue }

    static func between(_ original: DesignSystem, _ draft: DesignSystem) -> [Self] {
        Token.allCases.flatMap { token in
            Appearance.allCases.compactMap { mode -> Self? in
                let pinned = draft.isOverridden(token, mode)
                guard
                    original[token, mode] != draft[token, mode]
                        || original.isOverridden(token, mode) != pinned
                else { return nil }
                return Self(
                    token: token, mode: mode, before: original[token, mode], after: draft[token, mode],
                    pinned: pinned)
            }
        }
    }
}

struct SystemChanges: View {
    let original: DesignSystem
    let draft: DesignSystem

    var body: some View {
        let changes = SystemChange.between(original, draft)
        let changed = Set(changes.map(\.token))
        let screens = SummitScreen.allCases.filter { !$0.tokens(desktop: true).isDisjoint(with: changed) }
        let old = ContrastCoverage(original.contrastChecks)
        let new = ContrastCoverage(draft.contrastChecks)
        VStack(alignment: .leading, spacing: 10) {
            Text("\(changed.count) tokens · \(changes.count) appearance changes").font(.headline)
            Text(
                screens.isEmpty
                    ? "No Summit screens affected" : screens.map(\.rawValue).joined(separator: " · ")
            )
            .foregroundStyle(.secondary)
            Text(
                "Measured \(old.measured)/\(old.total) → \(new.measured)/\(new.total) · Failed \(old.failed) → \(new.failed) · Verify on device \(old.needsVerification) → \(new.needsVerification)"
            )
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(changes) { item in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(item.token.rawValue).font(.callout.monospaced())
                                if let usage = item.token.componentUsage {
                                    Text(usage).font(.caption).foregroundStyle(.secondary)
                                }
                                Text("\(item.mode.title) · \(item.pinned ? "Pinned" : "Automatic")").font(
                                    .caption
                                ).foregroundStyle(.secondary)
                            }
                            Spacer()
                            swatch(item.before)
                            Image(systemName: "arrow.right")
                            swatch(item.after)
                        }
                    }
                }
            }.frame(minHeight: 100, maxHeight: 240)
        }
    }

    private func swatch(_ value: TokenValue) -> some View {
        HStack {
            if case .color(let rgb) = value {
                Circle().fill(rgb.display).stroke(.primary.opacity(0.13)).frame(width: 18, height: 18)
                Text(rgb.hex).font(.callout.monospaced())
            } else {
                Label("System", systemImage: "apple.logo").font(.callout)
            }
        }
    }
}
