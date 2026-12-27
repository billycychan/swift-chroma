import ChromaCore
import SwiftUI

/// Illustrative combinations only. These do not add screen placements or measured checks.
enum InspectorSample {
    case label(on: Token)
    case surface
    case outline(on: Token)
    case divider
    case symbol

    init?(_ token: Token) {
        switch token {
        case .brandPrimary, .brandTertiary, .brandAccent, .brandComplementary:
            self = .symbol
        case .textDisabled, .actionDisabled, .textTertiary, .textQuaternary:
            self = .label(on: .backgroundPrimary)
        case .textInverse:
            self = .label(on: .textPrimary)
        case .backgroundSecondary, .backgroundTertiary, .backgroundGroupedTertiary,
            .surfacePrimary, .surfaceContainer, .fillPrimary, .fillSecondary, .fillQuaternary:
            self = .surface
        case .borderStandard, .borderStrong:
            self = .outline(on: .surfaceCard)
        case .borderFocus:
            self = .outline(on: .backgroundPrimary)
        case .separatorOpaque:
            self = .divider
        default: return nil
        }
    }
}

struct SummitUsage: View {
    let model: StudioModel
    private var token: Token { model.inspectedToken }

    var body: some View {
        let screens = model.usageScreens
        let visible = model.visibleTokens.contains(token)
        VStack(alignment: .leading, spacing: 7) {
            if screens.isEmpty {
                if token == .brandPrimary {
                    Text("Brand source").font(.headline)
                    Text("The primary action and tint follow this color unless pinned.")
                        .font(.callout).foregroundStyle(.secondary)
                } else {
                    Text("Available in the theme").font(.headline)
                    Text("No direct use in the current Summit screens.")
                        .font(.callout).foregroundStyle(.secondary)
                }
                if let sample = InspectorSample(token) {
                    component(sample)
                }
            } else {
                HStack {
                    Text(visible ? "Used in Summit" : "Show in Summit").font(.headline)
                    Spacer()
                    let hiding = visible && model.highlighting
                    Button(
                        hiding ? "Hide Highlights" : "Show Everywhere",
                        systemImage: hiding ? "scope" : "viewfinder", action: model.toggleHighlights
                    )
                    .labelStyle(.iconOnly).buttonStyle(.borderless)
                    .keyboardShortcut(.space, modifiers: [])
                    .help(hiding ? "Hide highlights (Space)" : "Show this color in Summit (Space)")
                }
                ForEach(screens, id: \.self) { screen in
                    usageLink(screen, here: visible && model.screen == screen)
                }
                if token == .borderSubtle || token == .separatorStandard {
                    enlargedDetail
                }
            }
            if !token.relatedColors.isEmpty {
                Text("Related colors").font(.headline).padding(.top, 5)
                ForEach(token.relatedColors, id: \.self) { related in
                    relatedLink(related)
                }
            }
        }
    }

    private func usageLink(_ screen: SummitScreen, here: Bool) -> some View {
        let title = token.usage(on: screen, desktop: model.desktop, session: model.previewSession)
        return Button {
            model.showUsage(on: screen)
        } label: {
            HStack(spacing: 7) {
                Text(token.macOnly ? "Mac" : screen.rawValue)
                    .font(.caption.weight(.medium)).foregroundStyle(.secondary)
                    .frame(width: 44, alignment: .leading)
                Text(title).font(.callout)
                Spacer(minLength: 0)
                Image(systemName: here ? "checkmark" : "arrow.up.right")
                    .font(.caption.bold()).foregroundStyle(here ? Color.accentColor : .secondary)
            }
            .padding(8)
            .background(.quaternary.opacity(0.65), in: .rect(cornerRadius: 8))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityValue(here ? "In view" : "Show example")
    }

    private func relatedLink(_ role: Token) -> some View {
        let color = SummitPaint(model.system, role, model.appearance, desktop: model.desktop)
        return Button {
            model.inspect(role, in: model.appearance)
        } label: {
            HStack {
                RoundedRectangle(cornerRadius: 5).fill(color.swatch).stroke(.primary.opacity(0.15))
                    .frame(width: 19, height: 19)
                Text("\(role.group.capitalized) · \(role.title)").font(.callout)
                Spacer(minLength: 0)
                if role.source == token || token.source == role {
                    let child = role.source == token ? role : token
                    let pinned = model.system.isOverridden(child, model.appearance)
                    Text(pinned ? "Pinned" : child == token ? "Source" : "Linked")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Image(systemName: "chevron.right").font(.caption2).foregroundStyle(.secondary)
            }.padding(.vertical, 2).contentShape(.rect)
        }
        .buttonStyle(.plain).help("Inspect Theme.\(role.rawValue)")
    }

    private func component(_ sample: InspectorSample) -> some View {
        let mode = model.appearance
        func paint(_ role: Token) -> Color {
            SummitPaint(model.system, role, mode, desktop: model.desktop).color
        }
        let selected = paint(token)
        return VStack(alignment: .leading, spacing: 4) {
            Text("Example · \(mode.title)").font(.caption).foregroundStyle(.secondary)
            Group {
                switch sample {
                case .label(let base):
                    Text(token == .actionDisabled ? "Save" : "Trail notes")
                        .foregroundStyle(selected)
                        .frame(maxWidth: .infinity, minHeight: 44).background(paint(base))
                case .surface:
                    Text("Trail notes").foregroundStyle(paint(.textPrimary))
                        .frame(maxWidth: .infinity, minHeight: 44).background(selected)
                case .outline(let base):
                    Text("Display name").foregroundStyle(paint(.textPrimary))
                        .frame(maxWidth: .infinity, minHeight: 44).background(paint(base))
                        .overlay { RoundedRectangle(cornerRadius: 8).strokeBorder(selected, lineWidth: 2) }
                case .divider:
                    HStack {
                        Text("Distance")
                        Rectangle().fill(selected).frame(width: 1, height: 26)
                        Text("Time")
                    }.foregroundStyle(paint(.textPrimary)).frame(maxWidth: .infinity, minHeight: 44)
                case .symbol:
                    Image(systemName: "mountain.2.fill").font(.title).foregroundStyle(selected)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
            }.background(paint(.backgroundPrimary)).clipShape(.rect(cornerRadius: 8))
        }
    }

    private var enlargedDetail: some View {
        let session = model.previewSession
        func paint(_ role: Token) -> Color {
            SummitPaint(model.system, role, model.appearance, desktop: model.desktop).color
        }
        return VStack(alignment: .leading, spacing: 5) {
            Text("Metrics · Enlarged").font(.caption).foregroundStyle(.secondary)
            HStack {
                Text(session.distance(session.route))
                Spacer()
                Rectangle().fill(paint(.separatorStandard)).frame(width: 4, height: 27)
                Spacer()
                Text(session.route.time)
            }
            .font(.headline).foregroundStyle(paint(.textPrimary))
            .padding(.horizontal, 21).padding(.vertical, 10)
            .background(paint(.surfaceCard), in: .rect(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12).strokeBorder(paint(.borderSubtle), lineWidth: 4)
            }
            .padding(6)
            .background(paint(.backgroundPrimary), in: .rect(cornerRadius: 12))
        }
    }
}
