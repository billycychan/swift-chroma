import AppKit
import ChromaCore
import SwiftUI

struct DevicePreview: View {
    @Bindable var model: StudioModel
    let dark: Bool
    var mode: Appearance {
        dark ? (model.increasedContrast ? .darkHigh : .dark) : (model.increasedContrast ? .lightHigh : .light)
    }
    var desktop: Bool { model.desktop }
    var session: SummitSession {
        guard model.highlighting && !model.interacting else { return model.summit }
        return model.summit.revealing(model.inspectedToken, on: model.screen)
    }
    var route: Trail { session.route }

    func color(_ token: Token) -> Color {
        if desktop, model.system[token, mode] == .system, let reference = token.appKitColor {
            let name: NSAppearance.Name =
                dark
                ? (mode.isHigh ? .accessibilityHighContrastDarkAqua : .darkAqua)
                : (mode.isHigh ? .accessibilityHighContrastAqua : .aqua)
            var resolved: NSColor?
            NSAppearance(named: name)?.performAsCurrentDrawingAppearance {
                resolved = reference.usingColorSpace(.sRGB)
            }
            if let resolved { return Color(nsColor: resolved) }
        }
        return model.system.preview(token, mode).display
    }

    var body: some View {
        Group {
            if desktop { window } else { phone }
        }.environment(\.colorScheme, dark ? .dark : .light)
            .tint(color(.actionTint))
            .shadow(color: .black.opacity(0.16), radius: 15, y: 9)
            .shadow(color: .black.opacity(0.10), radius: 3, y: 2)
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Summit · \(desktop ? "Mac" : "iPhone") · \(mode.title)")
    }

    /// Painted elements and their backgrounds remain independently selectable.
    @ContentBuilder
    func element<Content: View>(
        _ token: Token, action: (() -> Void)? = nil,
        related: Set<Token> = [], @ContentBuilder content: () -> Content
    ) -> some View {
        let highlighted =
            model.highlighting && (token == model.inspectedToken || related.contains(model.inspectedToken))
        let label = content()
            .foregroundStyle(color(token))
            .contentShape(.rect)
            .overlay {
                if highlighted {
                    GeometryReader { bounds in
                        let short = min(bounds.size.width, bounds.size.height) < 36
                        RoundedRectangle(cornerRadius: 6).strokeBorder(.white, lineWidth: 4)
                            .overlay { RoundedRectangle(cornerRadius: 6).strokeBorder(.indigo, lineWidth: 2) }
                            .padding(short ? -4 : 0)
                    }.allowsHitTesting(false)
                }
            }
        if model.interacting {
            if let action { Button(action: action) { label }.buttonStyle(.plain) } else { label }
        } else {
            Button {
                model.inspect(token, in: mode)
            } label: {
                label
            }
            .buttonStyle(.plain)
            .help("Inspect \(token.rawValue) · \(mode.title)")
            .accessibilityHint("Inspect \(token.rawValue) for \(mode.title)")
        }
    }

    func paint(_ token: Token) -> some View {
        element(token) { color(token) }.accessibilityLabel("Inspect \(token.rawValue)")
    }

    func landscape(_ index: Int = 0) -> some View {
        let tokens: [Token] = [
            .brandPrimary, .brandSecondary, .brandTertiary, .brandAccent, .brandComplementary,
        ]
        let colors = tokens.map { token in
            let color = model.system.preview(token, mode)
            guard dark, token == .brandPrimary || token == .brandSecondary else { return color }
            // Favor the shadow end of each adaptive brand ramp for the night silhouette.
            return TonalScale(color).colors[token == .brandPrimary ? 9 : 7]
        }
        let palette = Palette(colors: colors) ?? model.palette
        return element(.brandPrimary, related: Set(tokens)) {
            AlpineLandscape(palette: palette, dark: dark)
                .scaleEffect(index.isMultiple(of: 2) ? 1 : 1.35)
                .scaleEffect(x: index.isMultiple(of: 2) ? 1 : -1, y: 1)
                .clipped()
                .accessibilityLabel("Brand illustration")
        }
    }

    @ViewBuilder private var page: some View {
        VStack(spacing: 0) {
            switch model.screen {
            case .list: trailList
            case .detail: detail
            case .settings: settings
            }
        }.padding(.horizontal, desktop ? 20 : 15)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var background: Token { model.screen == .settings ? .backgroundGrouped : .backgroundPrimary }

    private var phone: some View {
        VStack(spacing: 0) {
            HStack(spacing: 4) {
                Text(verbatim: "9:41").padding(.leading, 8)
                Spacer()
                Image(systemName: "cellularbars")
                Image(systemName: "wifi")
                Image(systemName: "battery.100percent")
            }.font(.caption.bold()).foregroundStyle(color(.textPrimary))
                .padding(.horizontal, 18).frame(height: 35)
                .overlay { Capsule().fill(.black).frame(width: 82, height: 23) }.accessibilityHidden(true)
            page
            Capsule().fill(color(.textPrimary)).frame(width: 88, height: 4).padding(.vertical, 8)
        }
        .frame(width: 284, height: 568)
        .background { paint(background) }
        .clipShape(.rect(cornerRadius: 38))
        .padding(7).background(.black, in: .rect(cornerRadius: 45))
        .overlay {
            RoundedRectangle(cornerRadius: 45).strokeBorder(.gray, lineWidth: 1.5).allowsHitTesting(false)
        }
    }

    private var window: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    ForEach([Color.red, .yellow, .green], id: \.self) { dot in
                        Circle().fill(dot).frame(width: 11, height: 11)
                    }
                }.padding(9).accessibilityHidden(true)
                element(.textSecondary) { Text("SUMMIT").font(.caption.bold()).tracking(1.3).padding(8) }
                ForEach(SummitScreen.allCases, id: \.self) { screen in
                    let chosen = model.screen == screen
                    element(chosen ? .selectionForeground : .textPrimary, action: { model.screen = screen }) {
                        Label(screen.title, systemImage: screen.symbol)
                            .frame(maxWidth: .infinity, alignment: .leading).padding(7)
                    }.background {
                        if chosen { paint(.selectionBackground).clipShape(.rect(cornerRadius: 7)) }
                    }
                }
                Spacer()
            }.padding(10).frame(width: 137).background { paint(.surfaceSecondary) }
            paint(.separatorStandard).frame(width: 1)
            VStack(spacing: 0) {
                HStack {
                    element(.actionTint, action: { model.screen = .list }) {
                        Image(systemName: "chevron.left")
                    }
                    element(.textPrimary) { Text(model.screen.title).bold() }
                    Spacer()
                    element(.actionTint, action: { model.screen = .settings }) {
                        Image(systemName: "gearshape")
                    }
                }.padding(.horizontal, 18).frame(height: 44)
                    .background { paint(.surfaceElevated) }
                paint(.separatorStandard).frame(height: 1)
                page.padding(.vertical, 15).background { paint(background) }
            }
        }.frame(width: 590, height: 496)
            .clipShape(.rect(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16).strokeBorder(.primary.opacity(0.18)).allowsHitTesting(
                    false)
            }
    }
}
