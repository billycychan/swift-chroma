import ChromaCore
import SwiftUI

struct PaletteFan: View {
    let system: DesignSystem
    let select: (RGB) -> Void
    let reduceMotion: Bool
    let contrast: ColorSchemeContrast
    @State private var opened = false
    @State private var hovered: BrandFamily?

    private static let leaves: [BrandFamily] = [.secondary, .tertiary, .primary, .accent, .complementary]

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            ZStack(alignment: .bottom) {
                ForEach(Array(Self.leaves.enumerated()), id: \.element) { index, family in
                    let position = Double(index - 2)
                    let color = system.foundations[family]
                    let lifted = hovered == family && !reduceMotion
                    Group {
                        if family == .primary {
                            CopyButton(value: color.hex) { status in
                                leaf(family, width: width, status: status)
                            }
                            .help("Copy \(color.hex)")
                            .accessibilityLabel("Copy primary color")
                        } else {
                            Button {
                                select(color)
                            } label: {
                                leaf(family, width: width)
                            }
                            .help("Build from \(color.shadeName) · \(color.hex)")
                            .accessibilityLabel("Build from \(family.rawValue) color, \(color.shadeName)")
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityValue(color.hex)
                    .onHover { inside in
                        if inside { hovered = family } else if hovered == family { hovered = nil }
                    }
                    .offset(y: lifted ? -9 : 0)
                    .rotationEffect(
                        .degrees(opened || reduceMotion ? position * 30 : 0),
                        anchor: UnitPoint(x: 0.5, y: 0.78)
                    )
                    .offset(y: -width * 0.025)
                    .zIndex(2 - abs(position))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .animation(reduceMotion ? nil : .spring(duration: 0.65, bounce: 0.13), value: opened)
            .animation(reduceMotion ? nil : .smooth(duration: 0.18), value: hovered)
            .onAppear { opened = true }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Palette. Choose an outer card to make it the starting color.")
    }

    private func leaf(_ family: BrandFamily, width: CGFloat, status: String? = nil) -> some View {
        let source = system.foundations[family]
        let scale = system.foundations.scale(family)
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: width * 0.035, bottomLeadingRadius: width * 0.117,
            bottomTrailingRadius: width * 0.117, topTrailingRadius: width * 0.035, style: .circular)
        return VStack(spacing: 0) {
            ForEach([1, 2, 3, 4], id: \.self) { index in
                scale.colors[index].display.frame(height: width * 0.046)
            }
            source.display.overlay {
                if family == .primary {
                    VStack(spacing: 0) {
                        Text(status ?? source.hex).font(
                            .system(size: width * 0.032, weight: .medium, design: .monospaced))
                        Spacer()
                        Circle().fill(source.ink.opacity(0.88)).frame(width: width * 0.037)
                            .overlay { Circle().strokeBorder(source.display.opacity(0.35), lineWidth: 2) }
                    }.foregroundStyle(source.ink).padding(.top, width * 0.049).padding(
                        .bottom, width * 0.0985)
                }
            }
        }
        .frame(width: width * 0.234, height: width * 0.53)
        .clipShape(shape)
        .overlay { shape.strokeBorder(.primary.opacity(contrast == .increased ? 0.85 : 0.12)) }
        .contentShape(shape)
        .shadow(color: .black.opacity(0.16), radius: width * 0.014, y: width * 0.009)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.24), value: source)
    }
}
