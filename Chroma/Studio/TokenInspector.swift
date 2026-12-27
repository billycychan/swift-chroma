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
    private var token: Token { model.canvasToken }
    private var mode: Appearance { model.appearance }
    private var system: DesignSystem { model.system }
    private var paint: SummitPaint { SummitPaint(system, token, mode, desktop: model.canvasPaintsMac) }
    private var sample: RGB { paint.rgb }
    @State private var position = ScrollPosition(edge: .top)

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
                        Text(paint.value).monospaced()
                    }.frame(maxWidth: .infinity, alignment: .leading).padding(15)
                        .foregroundStyle(paint.ink)
                        .background(paint.swatch, in: .rect(cornerRadius: 13))
                        .overlay { RoundedRectangle(cornerRadius: 13).stroke(.primary.opacity(0.1)) }
                }.buttonStyle(.plain).help("Edit \(mode.title) color").draggable(sample.hex)
                if model.canvas == .summit {
                    SummitUsage(model: model)
                }
                Button("Show in Gallery", systemImage: "rectangle.on.rectangle") {
                    model.showInGallery(token)
                }
                .buttonStyle(.link)
                .help("Reveal this color in a gallery scenario")
                Divider()
                VStack(alignment: .leading, spacing: 6) {
                    Text("Appearances").font(.headline)
                    ForEach(Appearance.allCases, id: \.self) { variant in
                        appearanceRow(variant)
                    }
                }
                TokenAssignmentControls(
                    model: model, token: token, mode: mode, sample: sample, editing: $editing)
                if system[token, mode] == .system, let native = token.platformNames {
                    Text("UIKit .\(native.uiKit)\nAppKit .\(native.appKit.rawValue)")
                        .font(.caption.monospaced()).foregroundStyle(.secondary).textSelection(.enabled)
                }
                Divider()
                let checks = system.contrastChecks.filter {
                    $0.appearance == mode && ($0.foreground == token || $0.background == token)
                }
                if !checks.isEmpty {
                    let coverage = ContrastCoverage(checks)
                    Button {
                        reporting = true
                    } label: {
                        Label(
                            "\(coverage.measured)/\(coverage.total) measured · \(coverage.failed) failed · \(coverage.needsVerification) to verify",
                            systemImage: coverage.failed > 0
                                ? "exclamationmark.triangle" : "circle.lefthalf.filled")
                    }.buttonStyle(.link).font(.callout).fixedSize(horizontal: false, vertical: true)
                        .help("Review contrast checks for this token")
                }
                tones
            }.padding(17).frame(maxWidth: .infinity, alignment: .leading)
        }.scrollBounceBehavior(.basedOnSize)
            .scrollPosition($position)
            .onChange(of: token) { position.scrollTo(edge: .top) }
            .sheet(isPresented: $reporting) { AccessibilityReport(model: model, selected: true) }

    }

    private func appearanceRow(_ variant: Appearance) -> some View {
        let selected = mode == variant
        let paint = SummitPaint(system, token, variant, desktop: model.canvasPaintsMac)
        let value = system[token, variant] == .system ? "System" : paint.value
        let pinned = system.isOverridden(token, variant)
        return Button {
            model.appearance = variant
        } label: {
            HStack(spacing: 7) {
                RoundedRectangle(cornerRadius: 5).fill(paint.swatch).stroke(.primary.opacity(0.1))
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

extension DesignSystem {
    func assignmentLabel(_ token: Token, in mode: Appearance) -> String {
        switch (isOverridden(token, mode), self[token, mode]) {
        case (false, .system): "Automatic · System"
        case (false, .color): "Automatic · Generated"
        case (true, .system): "Pinned · System"
        case (true, .color): "Pinned · Fixed RGB"
        }
    }
}

struct TokenAssignmentControls: View {
    let model: StudioModel
    let token: Token
    let mode: Appearance
    let sample: RGB
    @Binding var editing: Bool

    var body: some View {
        let system = model.system
        VStack(alignment: .leading, spacing: 6) {
            Text(system.assignmentLabel(token, in: mode)).font(.callout).foregroundStyle(.secondary)
            HStack {
                Button("Edit…") { editing = true }
                if system.supportsSystem(token) {
                    Button("Pin System") { model.setToken(.system, for: token, in: mode) }
                        .disabled(system.isOverridden(token, mode) && system[token, mode] == .system)
                        .help("Keep the platform reference for this appearance")
                }
                Spacer()
                Button("Reset") { model.setToken(nil, for: token, in: mode) }
                    .disabled(!system.isOverridden(token, mode))
                    .help("Restore the automatic value for \(mode.title)")
            }
        }
        .sheet(isPresented: $editing) {
            ColorEditor(color: sample, tokenValue: system[token, mode]) {
                model.setToken(.color($0), for: token, in: mode)
            }
        }
    }
}
