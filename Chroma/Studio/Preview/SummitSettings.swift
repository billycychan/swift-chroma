import ChromaCore
import SwiftUI

extension DevicePreview {
    var settings: some View {
        VStack(alignment: .leading, spacing: 13) {
            if !desktop {
                HStack {
                    element(.textPrimary) {
                        Text("Settings").font(.system(.largeTitle, design: .rounded, weight: .bold))
                    }
                    Spacer()
                    element(.actionTint, action: { model.screen = .detail }) { Text("Done").bold() }
                }.padding(.vertical, 7)
            }
            group("Hiker") {
                HStack {
                    element(.brandSecondary) {
                        Image(systemName: "person.crop.circle.fill").font(.largeTitle)
                    }
                    VStack(alignment: .leading) {
                        element(.textSecondary) { Text("Display name").font(.caption) }
                        if model.interacting {
                            TextField("Your name", text: $model.summit.name).textFieldStyle(.plain)
                                .foregroundStyle(color(.textPrimary))
                        } else {
                            element(session.name.isEmpty ? .textPlaceholder : .textPrimary) {
                                Text(session.name.isEmpty ? "Your name" : session.name).lineLimit(1)
                            }
                        }
                    }
                    Spacer()
                }.padding(12)
            }
            group("Trail preferences") {
                HStack {
                    element(.textPrimary) { Text("Distance") }
                    Spacer()
                    if model.interacting {
                        Picker("Distance", selection: $model.summit.metric) {
                            Text("km").tag(true)
                            Text("mi").tag(false)
                        }.labelsHidden().pickerStyle(.segmented).frame(width: 94)
                    } else {
                        element(.actionTint) {
                            Label(
                                session.metric ? "Kilometers" : "Miles",
                                systemImage: "chevron.up.chevron.down")
                        }
                    }
                }.padding(12)
                paint(.separatorStandard).frame(height: 1)
                setting("Offline maps", icon: "map.fill", token: .statusSuccess, value: $model.summit.offline)
                paint(.separatorStandard).frame(height: 1)
                setting(
                    "Trail alerts", icon: "bell.fill", token: .statusInformation, value: $model.summit.alerts)
            }
            group("Library") {
                HStack {
                    element(
                        .textPrimary,
                        action: {
                            model.summit.query = ""
                            model.summit.favoritesOnly = true
                            model.screen = .list
                        }
                    ) {
                        Label("Saved trails", systemImage: "bookmark").frame(
                            maxWidth: .infinity, alignment: .leading)
                    }
                    element(.textSecondary) { Text("\(session.favorites.count)  ›") }
                }.padding(12)
                paint(.separatorStandard).frame(height: 1)
                element(.actionDestructive, action: { model.summit.favorites.removeAll() }) {
                    Label("Clear bookmarks", systemImage: "trash").frame(
                        maxWidth: .infinity, alignment: .leading
                    ).padding(12)
                }
            }
        }
    }

    private func group<Content: View>(_ title: String, @ContentBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            element(.textSecondary) { Text(title.uppercased()).tracking(0.7).font(.caption.weight(.medium)) }
                .padding(.leading, 8)
            VStack(spacing: 0) { content() }
                .background { paint(.backgroundGroupedSecondary) }.clipShape(.rect(cornerRadius: 12))
        }
    }

    private func setting(_ title: String, icon: String, token: Token, value: Binding<Bool>) -> some View {
        HStack {
            element(token) { Image(systemName: icon).frame(width: 21) }
            element(.textPrimary) { Text(title) }
            Spacer()
            if model.interacting {
                Toggle(title, isOn: value).labelsHidden().toggleStyle(.switch)
            } else {
                element(.actionTint) {
                    Toggle(title, isOn: .constant(value.wrappedValue)).labelsHidden().toggleStyle(.switch)
                        .allowsHitTesting(false)
                }
            }
        }.padding(.horizontal, 12).padding(.vertical, 9)
    }
}
