import ChromaCore
import SwiftUI

extension DevicePreview {
    var detail: some View {
        VStack(alignment: .leading, spacing: desktop ? 10 : 12) {
            if !desktop {
                HStack {
                    element(.actionTint, action: { model.screen = .list }) {
                        Label("Trails", systemImage: "chevron.left").font(.headline)
                    }
                    Spacer()
                    element(.actionTint, action: { model.screen = .settings }) {
                        Image(systemName: "slider.horizontal.3").font(.title3).frame(width: 28, height: 28)
                            .accessibilityLabel("Settings")
                    }
                }
            }
            landscape().frame(height: desktop ? 131 : 147).clipShape(.rect(cornerRadius: 15))
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    element(.textPrimary) {
                        Text(route.id).font(.system(.title, design: .rounded, weight: .bold))
                    }
                    element(.textSecondary) {
                        Label(route.location, systemImage: "mappin.and.ellipse").font(.callout)
                    }
                }
                Spacer()
                element(route.state) {
                    Label(
                        route.status,
                        systemImage: route.state == .statusSuccess
                            ? "checkmark.circle.fill" : "info.circle.fill"
                    )
                    .font(.callout.bold())
                }
            }.lineLimit(1).minimumScaleFactor(0.8)
            HStack(spacing: 0) {
                metric("Distance", session.distance(route))
                divider(vertical: true, height: 25)
                metric(
                    "Ascent",
                    session.metric ? "\(route.ascent) m" : "\(Int((Double(route.ascent)*3.281).rounded())) ft"
                )
                divider(vertical: true, height: 25)
                metric("Time", route.time)
            }.padding(.vertical, 12).background { card }
            VStack(spacing: 6) {
                HStack {
                    element(.textPrimary) { Text("Elevation").font(.callout.bold()) }
                    Spacer()
                    element(.textSecondary) {
                        Text(session.metric ? "1,245 m" : "4,085 ft").font(.caption.monospacedDigit())
                    }
                }
                element(.actionTint) { ElevationProfile(color: color(.actionTint)).frame(height: 42) }
            }.padding(12).background { card }
            Spacer(minLength: 0)
            HStack {
                let tracking = session.tracking
                let saved = session.favorites.contains(route.id)
                let closed = route.state == .statusError
                action(
                    .actionPrimary, .actionOnPrimary,
                    title: closed ? "Back to trails" : tracking ? "End hike" : "Start hike",
                    symbol: tracking ? "stop.fill" : "location.fill"
                ) {
                    if closed { model.screen = .list } else { model.summit.tracking.toggle() }
                }
                action(
                    .actionSecondary, .actionOnSecondary, title: saved ? "Saved" : "Save",
                    symbol: saved ? "bookmark.fill" : "bookmark"
                ) {
                    let current = route
                    model.summit.favorite(current)
                }
            }
        }
    }

    private var card: some View {
        let shape = RoundedRectangle(cornerRadius: 13)
        return paint(.surfaceCard, radius: 13).clipShape(shape)
            .overlay {
                Button {
                    model.inspect(.borderSubtle, in: mode)
                } label: {
                    shape.strokeBorder(color(.borderSubtle))
                        .contentShape(shape.inset(by: 2).stroke(lineWidth: 8))
                }
                .buttonStyle(.plain)
                .allowsHitTesting(!model.interacting)
                .accessibilityHidden(model.interacting)
                .accessibilityLabel("Inspect card border")
                .help("Inspect border.subtle · \(mode.title)")
                if model.outlines(.borderSubtle, in: mode) {
                    shape.stroke(.white, lineWidth: 4)
                        .overlay { shape.stroke(.indigo, lineWidth: 2) }
                        .padding(-3).allowsHitTesting(false)
                }
            }
    }

    private func action(
        _ fill: Token, _ label: Token, title: String, symbol: String, perform: @escaping () -> Void
    ) -> some View {
        ZStack {
            element(fill, action: perform, radius: desktop ? 9 : 21) { color(fill).frame(height: 42) }
                .accessibilityLabel(title)
            element(label, action: perform) { Label(title, systemImage: symbol).font(.headline) }
        }.clipShape(.rect(cornerRadius: desktop ? 9 : 21))
    }

    private func metric(_ title: String, _ value: String) -> some View {
        VStack(spacing: 3) {
            element(.textSecondary) { Text(title).font(.caption) }
            element(.textPrimary) { Text(value).font(.system(.headline, design: .rounded)) }
        }.frame(maxWidth: .infinity)
    }
}
