import ChromaCore
import SwiftUI

struct DevicePreview: View {
    @Bindable var model: StudioModel
    let dark: Bool
    var mode: Appearance {
        dark ? (model.increasedContrast ? .darkHigh : .dark) : (model.increasedContrast ? .lightHigh : .light)
    }
    var desktop: Bool { model.desktop }
    var session: SummitSession { model.previewSession }
    var route: Trail { session.route }

    func color(_ token: Token) -> Color {
        SummitPaint(model.system, token, mode, desktop: desktop).color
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
        _ token: Token, action: (() -> Void)? = nil, radius: CGFloat = 6, insetOutline: Bool = false,
        @ContentBuilder content: () -> Content
    ) -> some View {
        let highlighted = model.outlines(token, in: mode)
        let label = content()
            .foregroundStyle(color(token))
            .contentShape(.rect)
            .overlay {
                if highlighted {
                    GeometryReader { bounds in
                        let short = min(bounds.size.width, bounds.size.height) < 36
                        RoundedRectangle(cornerRadius: radius).strokeBorder(.white, lineWidth: 4)
                            .overlay {
                                RoundedRectangle(cornerRadius: radius).strokeBorder(.indigo, lineWidth: 2)
                            }
                            .padding(short && !insetOutline ? -4 : 0)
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

    func paint(_ token: Token, radius: CGFloat = 6) -> some View {
        element(token, radius: radius, insetOutline: true) { color(token) }
            .accessibilityLabel("Inspect \(token.rawValue)")
    }

    /// Reserve a larger hit area without widening the painted one-point rule.
    func divider(vertical: Bool = false, height: CGFloat? = nil) -> some View {
        element(.separatorStandard) {
            color(.separatorStandard)
                .frame(width: vertical ? 1 : nil, height: vertical ? height : 1)
                .padding(vertical ? .horizontal : .vertical, 4)
        }
        .frame(width: vertical ? 1 : nil, height: vertical ? height : 1)
        .accessibilityLabel("Inspect separator")
    }

    func landscape(_ index: Int = 0) -> some View {
        AlpineLandscape()
            .scaleEffect(index.isMultiple(of: 2) ? 1 : 1.35)
            .scaleEffect(x: index.isMultiple(of: 2) ? 1 : -1, y: 1)
            .clipped()
            .overlay {
                if !model.interacting { ArtworkInfo() }
            }
    }

    private struct ArtworkInfo: View {
        @State private var showing = false

        var body: some View {
            Button {
                showing = true
            } label: {
                Color.clear.contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("About Summit artwork")
            .help("Fixed artwork · Independent of the palette")
            .popover(isPresented: $showing) {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Summit artwork", systemImage: "photo").font(.headline)
                    Text("The landscape and thumbnails stay the same across palettes and appearances.")
                        .foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }.padding().frame(width: 235)
            }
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
                element(.textPrimary) { Text(verbatim: "9:41") }.padding(.leading, 8)
                Spacer()
                element(.textPrimary) {
                    HStack(spacing: 4) {
                        Image(systemName: "cellularbars")
                        Image(systemName: "wifi")
                        Image(systemName: "battery.100percent")
                    }
                }
            }.font(.caption.bold())
                .padding(.horizontal, 18).frame(height: 35)
                .overlay { Capsule().fill(.black).frame(width: 82, height: 23) }.accessibilityHidden(true)
            page
            element(.textPrimary) { Capsule().frame(width: 88, height: 4) }.padding(.vertical, 8)
                .accessibilityLabel("Home indicator")
        }
        .frame(width: 284, height: 568)
        .background { paint(background, radius: 38) }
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
                    }
                    .frame(maxWidth: .infinity, alignment: .leading).padding(7)
                    .background {
                        if chosen { paint(.selectionBackground).clipShape(.rect(cornerRadius: 7)) }
                    }
                }
                Spacer()
            }.padding(10).frame(width: 137).background { paint(.surfaceSecondary) }
            divider(vertical: true)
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
                divider()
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
