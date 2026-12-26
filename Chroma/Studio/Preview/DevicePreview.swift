import ChromaCore
import SwiftUI

struct DevicePreview: View {
    let model: StudioModel
    let dark: Bool
    let settings: Bool

    private var appearance: Appearance {
        dark ? (model.increasedContrast ? .darkHigh : .dark) : (model.increasedContrast ? .lightHigh : .light)
    }

    private func color(_ role: ThemeRole) -> Color { model.system.preview(role.token, appearance).display }

    var body: some View {
        ZStack {
            paint(.background) { color(.background) }
            VStack(spacing: 0) {
                statusBar
                if settings {
                    controls
                } else {
                    trail
                }
                Spacer(minLength: 8)
                callToAction
                    .padding(.top, 6)
                Capsule().fill(color(.primaryText)).frame(width: 85, height: 3)
                    .padding(.top, 14).padding(.bottom, 6)
            }
            .padding(.horizontal, 15)
            .foregroundStyle(color(.primaryText))
        }
        .frame(width: 268, height: 552)
        .clipShape(.rect(cornerRadius: 36))
        .padding(7)
        .background(.black, in: .rect(cornerRadius: 43))
        .overlay {
            RoundedRectangle(cornerRadius: 43).strokeBorder(
                LinearGradient(
                    colors: [.gray, .black, .gray], startPoint: .topLeading, endPoint: .bottomTrailing),
                lineWidth: 1.5
            ).allowsHitTesting(false)
        }
        .shadow(color: .black.opacity(0.19), radius: 17, y: 10)
        .shadow(color: .black.opacity(0.12), radius: 3, y: 2)
    }

    private func paint<Content: View>(_ role: ThemeRole, @ContentBuilder label: @escaping () -> Content)
        -> some View
    {
        Button {
            model.inspect(role.token, in: appearance)
        } label: {
            label()
        }
        .buttonStyle(.plain).help("Inspect \(role.token.rawValue)")
    }

    private var statusBar: some View {
        HStack(spacing: 4) {
            Text(verbatim: "9:41").padding(.leading, 11)
            Spacer()
            Image(systemName: "cellularbars")
            Image(systemName: "wifi")
            Image(systemName: "battery.100percent").font(.headline)
        }
        .font(.caption.bold())
        .padding(.trailing, 4)
        .frame(height: 34)
        .overlay { Capsule().fill(.black).frame(width: 80, height: 23) }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private func heading(_ title: LocalizedStringKey, icon: String) -> some View {
        HStack {
            paint(.primaryText) {
                Text(title).font(.system(.largeTitle, design: .rounded, weight: .bold))
            }
            Spacer()
            paint(.accent) {
                Image(systemName: icon).font(.title3.weight(.semibold))
                    .foregroundStyle(color(.accent)).frame(width: 30, height: 30)
                    .background(color(.surface), in: .circle)
            }
        }
        .padding(.vertical, 10)
    }

    private var trail: some View {
        VStack(alignment: .leading, spacing: 0) {
            heading("Explore", icon: "bookmark.fill")
            AlpineLandscape(palette: model.palette, dark: dark)
                .frame(height: 148).clipShape(.rect(cornerRadius: 18))
                .allowsHitTesting(false)
            paint(.primaryText) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Cascade Loop").font(.system(.title, design: .rounded, weight: .bold))
                    Label("North Cascades · Washington", systemImage: "mappin.and.ellipse")
                        .font(.callout)
                }.padding(.vertical, 12)
            }
            card {
                HStack(spacing: 0) {
                    metric("Distance", "8.4 km")
                    metric("Ascent", "420 m")
                    metric("Time", "2h 35m")
                }
                .padding(.vertical, 12)
            }
            .padding(.bottom, 10)
            card {
                VStack(spacing: 6) {
                    HStack {
                        paint(.primaryText) { Text("Elevation").font(.callout.bold()) }
                        Spacer()
                        paint(.primaryText) { Text("1,245 m").font(.caption.monospacedDigit()) }
                    }
                    paint(.accent) { ElevationProfile(color: color(.accent)).frame(height: 41) }
                }.padding(12)
            }
        }
    }

    private func metric(_ title: LocalizedStringKey, _ value: LocalizedStringKey) -> some View {
        paint(.primaryText) {
            VStack(spacing: 3) {
                Text(title).font(.caption)
                Text(value).font(.system(.headline, design: .rounded))
            }
        }.frame(maxWidth: .infinity)
    }

    private func card<Content: View>(@ContentBuilder content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity)
            .background { paint(.surface) { color(.surface) } }
            .clipShape(.rect(cornerRadius: 16))
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 14) {
            heading("Settings", icon: "gearshape.fill")
            card {
                HStack(spacing: 12) {
                    paint(.accent) {
                        Image(systemName: "mountain.2.fill").font(.title)
                            .foregroundStyle(color(.onAccent))
                            .frame(width: 46, height: 46).background(color(.accent), in: .circle)
                    }
                    paint(.primaryText) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Alex Morgan").font(.headline)
                            Text("12 trails saved").font(.caption)
                        }
                    }
                    Spacer()
                    Image(systemName: "chevron.right").font(.caption)
                }.padding(14)
            }
            sectionTitle("Trail preferences")
            card {
                VStack(spacing: 0) {
                    row("Offline maps", symbol: "map.fill", enabled: true)
                    row("Trail alerts", symbol: "bell.fill", enabled: false)
                    row("Share location", symbol: "location.fill", enabled: true)
                }.padding(.horizontal, 12).padding(.vertical, 4)
            }
            sectionTitle("Activity")
            card {
                VStack(spacing: 0) {
                    row("My routes", symbol: "point.topleft.down.to.point.bottomright.curvepath.fill")
                    row("Saved hikes", symbol: "heart.fill")
                }.padding(.horizontal, 12).padding(.vertical, 4)
            }
        }
    }

    private func sectionTitle(_ text: LocalizedStringKey) -> some View {
        paint(.primaryText) {
            Text(text).font(.callout.weight(.semibold)).padding(.leading, 4)
        }
    }

    private func row(_ title: LocalizedStringKey, symbol: String, enabled: Bool? = nil) -> some View {
        HStack(spacing: 10) {
            paint(.accent) {
                Image(systemName: symbol).foregroundStyle(color(.accent)).frame(width: 22, height: 24)
            }
            paint(.primaryText) { Text(title) }
            Spacer()
            if let enabled {
                paint(enabled ? .accent : .background) {
                    Capsule().fill(enabled ? color(.accent) : color(.background))
                        .frame(width: 35, height: 21)
                        .overlay(alignment: enabled ? .trailing : .leading) {
                            Circle().fill(.white).frame(width: 17).padding(2)
                                .shadow(color: .black.opacity(0.15), radius: 2, y: 1)
                        }
                }
            } else {
                Image(systemName: "chevron.right").font(.caption)
            }
        }.frame(height: 39)
    }

    private var callToAction: some View {
        ZStack {
            paint(.accent) { color(.accent).frame(height: 41) }
            paint(.onAccent) {
                Label(
                    settings ? "Save changes" : "Start hike",
                    systemImage: settings ? "checkmark" : "location.fill"
                )
                .font(.headline).foregroundStyle(color(.onAccent))
            }
        }.clipShape(.capsule)
    }
}
