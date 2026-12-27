import ChromaCore
import SwiftUI

extension DevicePreview {
    var trailList: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                element(.textPrimary) {
                    Text(session.favoritesOnly ? "Saved" : "Trails").font(
                        .system(.largeTitle, design: .rounded, weight: .bold))
                }
                Spacer()
                element(.actionTint, action: { model.summit.favoritesOnly.toggle() }) {
                    Image(systemName: session.favoritesOnly ? "bookmark.fill" : "bookmark").font(.title3)
                        .frame(width: 30, height: 30).accessibilityLabel("Show saved trails")
                }
            }
            HStack {
                element(.textPlaceholder) { Image(systemName: "magnifyingglass") }
                if model.interacting {
                    TextField("Find a trail", text: $model.summit.query).textFieldStyle(.plain)
                        .foregroundStyle(color(.textPrimary))
                } else if session.query.isEmpty {
                    element(.textPlaceholder) { Text("Find a trail") }
                } else {
                    element(.textPrimary) { Text(session.query).lineLimit(1) }
                }
                Spacer()
            }.padding(9).background { paint(.fillTertiary, radius: 10).clipShape(.rect(cornerRadius: 10)) }
            HStack {
                element(.textSecondary) { Text("WASHINGTON & OREGON").tracking(0.7) }
                Spacer()
                element(.textSecondary) { Text("\(session.filtered.count) trails") }
            }.font(.caption.bold()).padding(.top, 5)
            VStack(spacing: 0) {
                if session.filtered.isEmpty {
                    element(.textSecondary) { Text("No trails found").padding(.vertical, 28) }
                }
                ForEach(session.filtered) { trail in
                    trailRow(trail).padding(.vertical, desktop ? 7 : 9)
                    divider()
                }
            }
            Spacer(minLength: 0)
            if !desktop {
                HStack {
                    tab(.list)
                    tab(.detail)
                    tab(.settings)
                }.padding(.vertical, 5)
            }
        }
    }

    private func tab(_ screen: SummitScreen) -> some View {
        let navigate = { model.screen = screen }
        return element(model.screen == screen ? .actionTint : .textSecondary, action: navigate) {
            VStack(spacing: 3) {
                Image(systemName: screen.symbol).font(.title3)
                Text(screen.title).font(.caption.weight(.medium))
            }.frame(maxWidth: .infinity)
        }
    }

    private func trailRow(_ trail: Trail) -> some View {
        let revealed = !desktop && session.revealed == trail.id
        let index = Trail.routes.firstIndex(where: { $0.id == trail.id }) ?? 0
        let saved = session.favorites.contains(trail.id)
        let open = {
            model.summit.route = trail
            model.summit.tracking = false
            model.screen = .detail
        }
        let toggle = { model.summit.favorite(trail) }
        return HStack(spacing: 9) {
            landscape(index).frame(width: desktop ? 69 : 45, height: 44)
                .clipShape(.rect(cornerRadius: 9))
            VStack(alignment: .leading, spacing: 4) {
                element(.textPrimary, action: open) { Text(trail.id).font(.headline) }
                element(.textSecondary, action: open) {
                    Text(desktop ? trail.location : session.distance(trail)).font(.callout)
                }
            }
            Spacer(minLength: 0)
            if desktop {
                element(.textSecondary, action: open) { Text(session.distance(trail)).monospacedDigit() }
            }
            if !revealed {
                element(trail.state, action: open) {
                    Label(
                        trail.status,
                        systemImage: trail.state == .statusError ? "xmark.circle.fill" : "circle.fill"
                    )
                    .font(.caption.bold()).padding(6)
                    .background(color(trail.state).opacity(0.1), in: .capsule)
                }
            }
            if revealed || desktop {
                element(saved ? .actionDestructive : .actionTint, action: toggle) {
                    Image(systemName: saved ? "bookmark.slash" : "bookmark").frame(width: 29, height: 35)
                        .accessibilityLabel(saved ? "Remove bookmark" : "Bookmark trail")
                }
            } else {
                element(.actionTint, action: open) {
                    Image(systemName: "chevron.right").font(.caption.bold())
                }
            }
        }.lineLimit(1)
            .contentShape(.rect)
            .simultaneousGesture(
                DragGesture(minimumDistance: 20).onEnded { drag in
                    guard model.interacting, !desktop,
                        abs(drag.translation.width) > abs(drag.translation.height)
                    else { return }
                    model.summit.revealed = drag.translation.width < 0 ? trail.id : nil
                }
            )
            .contextMenu {
                if model.interacting {
                    Button("Show Detail", action: open)
                    Button(saved ? "Remove Bookmark" : "Bookmark", action: toggle)
                    if !desktop {
                        Button("Reveal Swipe Action") { model.summit.revealed = trail.id }
                    }
                }
            }
    }
}
