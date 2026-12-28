import ChromaCore
import SwiftUI

struct WelcomeView: View {
    let mode: WelcomeMode
    let reduceMotion: Bool
    let contrast: ColorSchemeContrast
    let finish: (DirectionProposal?) -> Void
    @State private var draft = FirstPalette()
    @State private var showingContrast = false
    @FocusState private var editing: Bool

    var body: some View {
        GeometryReader { proxy in
            let small = proxy.size.width < 850 || proxy.size.height < 550
            let width = min(960, proxy.size.width - (small ? 52 : 100))
            let art = min(width * 0.50, max(310, proxy.size.height * 0.72))
            ScrollView {
                HStack(spacing: 0) {
                    controls(small: small).frame(width: width * 0.44, alignment: .leading)
                    Spacer(minLength: 8)
                    VStack(spacing: small ? 16 : 26) {
                        PaletteFan(
                            system: draft.system, select: choose, reduceMotion: reduceMotion,
                            contrast: contrast
                        )
                        .frame(width: art, height: art * 0.61)
                        actionPreview
                            .frame(width: art * 0.94)
                    }
                }
                .frame(width: width)
                .padding(.vertical, 24)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private func controls(small: Bool) -> some View {
        VStack(alignment: .leading, spacing: small ? 19 : 29) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Start with a color.")
                    .font(.system(size: small ? 30 : 43, weight: .bold))
                    .tracking(-1.2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text("See how your palette adapts to light and dark, then use it in SwiftUI.")
                    .font(.system(size: small ? 15 : 18))
                    .foregroundStyle(.secondary)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 340, alignment: .leading)
            }

            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: small ? 8 : 12) {
                    ForEach(FirstPalette.starters, id: \.self) { color in
                        let selected = draft.valid && draft.seed == color
                        Button {
                            choose(color)
                        } label: {
                            Circle().fill(color.display)
                                .strokeBorder(.primary.opacity(contrast == .increased ? 0.8 : 0.15))
                                .frame(width: small ? 34 : 42, height: small ? 34 : 42)
                                .overlay {
                                    if selected {
                                        Image(systemName: "checkmark").font(.headline.bold()).foregroundStyle(
                                            color.ink)
                                    }
                                }
                                .padding(3)
                                .overlay { if selected { Circle().strokeBorder(.primary, lineWidth: 2) } }
                                .contentShape(.circle)
                        }
                        .buttonStyle(.plain)
                        .help("\(color.shadeName) · \(color.hex)")
                        .accessibilityLabel(color.shadeName)
                        .accessibilityValue(color.hex)
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
                HStack(spacing: 8) {
                    TextField("Hex color", text: $draft.hex, prompt: Text("#RRGGBB"))
                        .textFieldStyle(.roundedBorder).font(.body.monospaced()).frame(width: 108)
                        .focused($editing)
                        .onSubmit { editing = false }
                        .accessibilityLabel("Hex color").accessibilityHint("Enter six hexadecimal digits")
                    ScreenColorButton(apply: choose)
                    if draft.valid {
                        Text(draft.seed.shadeName).foregroundStyle(.secondary)
                    }
                }.controlSize(.large)
                if !draft.valid {
                    Label("Enter six hex digits, like #5B45D5.", systemImage: "exclamationmark.circle")
                        .font(.callout).fixedSize(horizontal: false, vertical: true)
                }
            }

            VStack(alignment: .leading, spacing: 13) {
                HStack(spacing: 12) {
                    Button(mode == .replay ? "Review Theme…" : "Use This Palette") {
                        if let proposal = draft.proposal { finish(proposal) }
                    }
                    .buttonStyle(.borderedProminent).controlSize(.large)
                    .keyboardShortcut(.defaultAction).disabled(!draft.valid)
                    Button(mode == .replay ? "Back to Studio" : "Skip") { finish(nil) }
                        .buttonStyle(.borderless).keyboardShortcut(.cancelAction)
                }
                Label("Generated on this Mac", systemImage: "lock")
                    .font(.callout).foregroundStyle(.secondary)
                    .help("This palette is calculated locally. No account or model download is required.")
            }
        }
    }

    private func choose(_ color: RGB) {
        editing = false
        draft.hex = color.hex
    }

    private var actionPreview: some View {
        VStack(spacing: 12) {
            HStack(spacing: 0) {
                example(contrast == .increased ? .lightHigh : .light)
                example(contrast == .increased ? .darkHigh : .dark)
            }
            .clipShape(.rect(cornerRadius: 20))
            .overlay {
                RoundedRectangle(cornerRadius: 20).strokeBorder(
                    .primary.opacity(contrast == .increased ? 0.7 : 0.13))
            }
            CopyButton(value: ".appActionPrimary") { status in
                Label(
                    status ?? ".appActionPrimary", systemImage: status == nil ? "doc.on.doc" : "checkmark"
                )
                .font(.callout.monospaced())
            }
            .buttonStyle(.plain).foregroundStyle(.secondary)
            .help("Copy the SwiftUI reference for the default AppColors.swift file")
        }
    }

    private func example(_ mode: Appearance) -> some View {
        let system = draft.system
        let fill = system.preview(.actionPrimary, mode)
        let ink = system.preview(.actionOnPrimary, mode)
        let evaluation = TextContrast(ink, on: fill)
        let rating = evaluation.normalAAA ? "AAA" : evaluation.normalAA ? "AA" : "Below AA"
        let ratio = evaluation.ratio.formatted(.number.precision(.fractionLength(2)))
        let detail = "\(rating) · \(ratio):1"
        return Button {
            showingContrast.toggle()
        } label: {
            VStack(spacing: 10) {
                HStack {
                    Image(systemName: mode.isDark ? "moon.fill" : "sun.max.fill")
                    Text(fill.hex).font(.callout.monospaced())
                }
                .foregroundStyle(system.preview(.textPrimary, mode).display)
                Group {
                    if showingContrast {
                        Text(detail).font(.callout.bold().monospacedDigit())
                    } else {
                        Label("Start hike", systemImage: "location.fill").font(.headline)
                    }
                }
                .lineLimit(1).minimumScaleFactor(0.85)
                .foregroundStyle(ink.display)
                .frame(maxWidth: .infinity).frame(height: 38)
                .background(fill.display, in: .capsule)
            }
            .padding(14)
            .background(system.preview(.backgroundPrimary, mode).display)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .help(showingContrast ? "Show the button label" : "Show text contrast for both appearances")
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.16), value: showingContrast)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.22), value: fill)
        .accessibilityLabel("\(mode.title) · \(showingContrast ? "Show button label" : "Show text contrast")")
        .accessibilityValue("Background \(fill.hex), text \(ink.hex), contrast \(detail)")
    }
}
