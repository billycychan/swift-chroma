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
    @State private var exporting = false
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
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(token.group.capitalized).font(.callout.weight(.medium)).foregroundStyle(.secondary)
                    Text(token.title).font(.title.bold()).accessibilityAddTraits(.isHeader)
                    let selection =
                        model.swiftFile?.record.selection ?? SwiftSelection(focusing: .role(token))
                    let packaged =
                        model.exportDirectory != nil
                        || model.packages.packages.contains { $0.id == model.options.packageID }
                    let path = packaged ? "Theme.\(token.rawValue)" : selection.accessor(.role(token))
                    let included = selection.colors.contains(.role(token))
                    if packaged || included {
                        CopyButton(value: path) { state in
                            HStack {
                                Text(state ?? path).font(.callout.monospaced())
                                Image(systemName: "doc.on.doc")
                            }
                        }.buttonStyle(.link)
                            .help(
                                packaged
                                    ? "Copy reference for use with import \(model.options.module)"
                                    : "Copy SwiftUI reference. Include this role in your Swift file."
                            )
                            .accessibilityLabel("Copy reference \(path)")
                    }
                    let command =
                        model.swiftFile == nil
                        ? "Use in Xcode…" : included ? "Edit Swift File…" : "Add to Swift File…"
                    Button(command, systemImage: "swift") { exporting = true }
                        .controlSize(.small)
                }
                HStack(spacing: 10) {
                    Button {
                        editing = true
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(system[token, mode] == .system ? "System sample" : sample.shadeName)
                                .font(.headline)
                            Text(paint.value).font(.body.monospaced())
                        }.frame(maxWidth: .infinity, alignment: .leading).contentShape(.rect)
                    }
                    .buttonStyle(.plain).help("Edit \(mode.title) color")
                    .accessibilityHint("Edit the \(mode.title) appearance")
                    CopyButton(value: sample.hex) { status in
                        Image(
                            systemName: status == nil
                                ? "doc.on.doc" : status == "Copied" ? "checkmark" : "exclamationmark.triangle"
                        )
                        .frame(width: 30, height: 30)
                        .background(paint.ink.opacity(0.12), in: .circle)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Copy \(mode.title) RGB hex \(sample.hex)")
                    .help(
                        system[token, mode] == .system
                            ? "Copy sample RGB only, without opacity or the system reference"
                            : "Copy \(sample.hex)")
                }
                .padding(13).foregroundStyle(paint.ink)
                .background(paint.swatch, in: .rect(cornerRadius: 13))
                .overlay {
                    RoundedRectangle(cornerRadius: 13).stroke(.primary.opacity(0.12)).allowsHitTesting(false)
                }
                .draggable(sample.hex)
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
                let samples = model.canvasPaintsMac ? Appearance.contrastSamples(for: [mode]) : [:]
                let checks = system.contrastChecks(for: token, in: mode, using: samples)
                if !checks.isEmpty {
                    let coverage = ContrastCoverage(checks)
                    Button {
                        reporting = true
                    } label: {
                        Label(
                            coverage.summary,
                            systemImage: coverage.belowTarget > 0 ? "exclamationmark.triangle" : "checklist")
                    }.buttonStyle(.link).font(.callout).fixedSize(horizontal: false, vertical: true)
                        .help("Review contrast checks for this token")
                }
                tones
                Divider()
                if model.canvas == .summit {
                    SummitUsage(model: model)
                }
                Button("Show in Gallery", systemImage: "rectangle.on.rectangle") {
                    model.showInGallery(token)
                }
                .buttonStyle(.link)
                .help("Reveal this color in the Gallery")
            }.padding(17).frame(maxWidth: .infinity, alignment: .leading)
        }.scrollBounceBehavior(.basedOnSize)
            .scrollPosition($position)
            .onChange(of: token) { position.scrollTo(edge: .top) }
            .sheet(isPresented: $exporting) { SwiftFileSheet(model: model, including: .role(token)) }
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
                if selected { Image(systemName: "checkmark").font(.caption.bold()).accessibilityHidden(true) }
                Spacer(minLength: 1)
                if pinned { Image(systemName: "pin.fill").font(.caption) }
                Text(value).font(.callout.monospaced())
            }.padding(6)
                .background(selected ? Color.accentColor.opacity(0.12) : .clear, in: .rect(cornerRadius: 8))
                .contentShape(.rect)
        }.buttonStyle(.plain)
            .accessibilityAddTraits(selected ? .isSelected : [])
            .accessibilityLabel("\(variant.title), \(value)")
            .accessibilityValue(pinned ? "Pinned" : "Automatic")
            .dropDestination(for: String.self, isEnabled: true) { items, _ in
                guard let text = items.first, let parsed = RGB(userInput: text) else { return }
                model.appearance = variant
                model.setToken(.color(parsed), for: token, in: variant)
            }
    }

    private var tones: some View {
        let scale = system.foundations.scale(family)
        return VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text("Pin tone").font(.headline)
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
                        .accessibilityAddTraits(system[token, mode] == .color(color) ? .isSelected : [])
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
            Button {
                model.setToken(.color(model.selected), for: token, in: mode)
            } label: {
                HStack {
                    Circle().fill(model.selected.display).stroke(.primary.opacity(0.15)).frame(
                        width: 14, height: 14)
                    Text("Pin selected source")
                    Spacer()
                    Text(model.selected.hex).font(.callout.monospaced())
                }
            }
            .disabled(system.isOverridden(token, mode) && system[token, mode] == .color(model.selected))
            .help(
                "Pin the selected palette color in \(mode.title). You can also drop a hex onto an appearance."
            )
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
                Button("Edit…", systemImage: "pencil") { editing = true }
                    .accessibilityLabel("Edit \(token.title) in \(mode.title)")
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
