import ChromaCore
import SwiftUI

extension Appearance {
    var title: String {
        switch self {
        case .light: "Light"
        case .dark: "Dark"
        case .lightHigh: "Light · High"
        case .darkHigh: "Dark · High"
        }
    }
}

struct TokenInspector: View {
    let model: StudioModel
    @State private var editing = false
    @State private var reporting = false
    @State private var family: BrandFamily = .primary
    private var token: Token { model.inspectedToken }
    private var mode: Appearance { model.appearance }
    private var system: DesignSystem { model.system }
    private var sample: RGB { system.preview(token, mode) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(token.group.capitalized).font(.callout.weight(.medium)).foregroundStyle(.secondary)
                    Text(token.title).font(.title.bold())
                    CopyButton(value: "Theme.\(token.rawValue)") { state in
                        HStack {
                            Text(state ?? "Theme.\(token.rawValue)").font(.callout.monospaced())
                            Image(systemName: "doc.on.doc")
                        }
                    }.buttonStyle(.link).help("Copy the SwiftUI accessor")
                }
                Button {
                    editing = true
                } label: {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(system[token, mode] == .system ? "System sample" : sample.shadeName).font(
                            .headline)
                        Text(sample.hex).monospaced()
                    }.frame(maxWidth: .infinity, alignment: .leading).padding(15)
                        .foregroundStyle(sample.ink)
                        .background(sample.display, in: .rect(cornerRadius: 13))
                        .overlay { RoundedRectangle(cornerRadius: 13).stroke(.primary.opacity(0.1)) }
                }.buttonStyle(.plain).help("Edit \(mode.title) color").draggable(sample.hex)
                VStack(alignment: .leading, spacing: 6) {
                    Text("Appearances").font(.headline)
                    ForEach(Appearance.allCases, id: \.self) { variant in
                        appearanceRow(variant)
                    }
                }
                HStack {
                    Button("Edit…") { editing = true }
                    if system.supportsSystem(token) {
                        Button("System") { model.setToken(.system, for: token, in: mode) }
                            .help("Pin the platform reference for this appearance")
                    }
                    Spacer()
                    Button("Reset") { model.setToken(nil, for: token, in: mode) }
                        .disabled(!system.isOverridden(token, mode))
                        .help("Restore the automatic value for \(mode.title)")
                }
                if system[token, mode] == .system, let native = token.platformNames {
                    Text("UIKit .\(native.uiKit)\nAppKit .\(native.appKit.rawValue)")
                        .font(.caption.monospaced()).foregroundStyle(.secondary).textSelection(.enabled)
                }
                Divider()
                let checks = system.contrastChecks.filter {
                    $0.appearance == mode && ($0.foreground == token || $0.background == token)
                }
                if !checks.isEmpty {
                    let failures = checks.count { $0.passes == false }
                    let pending = checks.count { $0.passes == nil }
                    Button {
                        reporting = true
                    } label: {
                        Label(
                            "\(failures) failed · \(pending) to verify · \(checks.count) total",
                            systemImage: failures > 0 ? "exclamationmark.triangle" : "circle.lefthalf.filled")
                    }.buttonStyle(.link).help("Review contrast checks for this token")
                }
                usage
                tones
            }.padding(17).frame(maxWidth: .infinity, alignment: .leading)
        }.scrollBounceBehavior(.basedOnSize)
            .sheet(isPresented: $reporting) { AccessibilityReport(model: model, selected: true) }
            .sheet(isPresented: $editing) {
                ColorEditor(color: sample) { model.setToken(.color($0), for: token, in: mode) }
            }
    }

    private func appearanceRow(_ variant: Appearance) -> some View {
        let selected = mode == variant
        let rgb = system.preview(token, variant)
        let value = system[token, variant] == .system ? "System" : rgb.hex
        let pinned = system.isOverridden(token, variant)
        return Button {
            model.appearance = variant
        } label: {
            HStack(spacing: 7) {
                RoundedRectangle(cornerRadius: 5).fill(rgb.display).stroke(.primary.opacity(0.1))
                    .frame(width: 21, height: 21)
                Text(variant.title)
                Spacer(minLength: 1)
                if pinned { Image(systemName: "pin.fill").font(.caption) }
                Text(value).font(.callout.monospaced())
            }.padding(7)
                .background(selected ? Color.accentColor.opacity(0.12) : .clear, in: .rect(cornerRadius: 8))
                .contentShape(.rect)
        }.buttonStyle(.plain)
            .accessibilityAddTraits(selected ? .isSelected : [])
            .accessibilityValue(pinned ? "Pinned" : "Automatic")
            .dropDestination(for: String.self, isEnabled: true) { items, _ in
                guard let text = items.first, let parsed = RGB(hex: text) else { return }
                model.appearance = variant
                model.setToken(.color(parsed), for: token, in: variant)
            }
    }

    private var usage: some View {
        let screens = SummitScreen.allCases.filter { $0.tokens(desktop: model.desktop).contains(token) }
        return VStack(alignment: .leading, spacing: 8) {
            Text("Used in Summit").font(.headline)
            if screens.isEmpty {
                Text("Available in the package. No usage on this device.").font(.callout).foregroundStyle(
                    .secondary)
            } else {
                HStack {
                    ForEach(screens, id: \.self) { screen in
                        Button(screen.rawValue) {
                            model.screen = screen
                            model.interacting = false
                            model.highlighting = true
                        }
                    }
                }
                Button(model.highlighting ? "Hide Highlights" : "Show Everywhere", systemImage: "scope") {
                    model.interacting = false
                    model.highlighting.toggle()
                    if model.highlighting, !screens.contains(model.screen), let first = screens.first {
                        model.screen = first
                    }
                }.keyboardShortcut(.space, modifiers: []).buttonStyle(.link)
            }
            Divider()
        }
    }

    private var tones: some View {
        let scale = system.foundations.scale(family)
        return VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text("Assign tone").font(.headline)
                Spacer()
                Picker("Source family", selection: $family) {
                    ForEach(BrandFamily.allCases, id: \.self) { color in
                        Text(color.rawValue.capitalized).tag(color)
                    }
                }.labelsHidden().fixedSize()
            }
            HStack(spacing: 1) {
                ForEach(scale.colors.indices, id: \.self) { index in
                    let color = scale.colors[index]
                    let label = "\(family.rawValue) \(TonalScale.levels[index]) · \(color.hex)"
                    Button {
                        model.setToken(.color(color), for: token, in: mode)
                    } label: {
                        color.display.frame(height: 36).overlay {
                            if system[token, mode] == .color(color) {
                                Image(systemName: "checkmark").foregroundStyle(color.ink)
                            }
                        }
                    }.buttonStyle(.plain).help(label).accessibilityLabel("Assign \(label)")
                }
            }.clipShape(.rect(cornerRadius: 7))
            HStack {
                Text("50")
                Spacer()
                Text("500")
                Spacer()
                Text("950")
            }
            .font(.caption.monospacedDigit()).foregroundStyle(.secondary)
            Text("Choose a tone or drop a hex on an appearance to pin it.")
                .font(.callout).foregroundStyle(.secondary)
        }
    }
}
