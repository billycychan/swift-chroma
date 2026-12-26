import ChromaIntelligence
import SwiftUI

struct PreviewPanel: View {
    @Bindable var model: StudioModel
    private var comparing: Bool { model.comparing }

    var body: some View {
        VStack(spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack {
                    screen
                    Spacer()
                    controls
                }
                VStack {
                    screen
                    controls
                }
            }.padding(12)
            ScrollView([.horizontal, .vertical]) {
                HStack(spacing: 28) {
                    if comparing {
                        DevicePreview(model: model, dark: false)
                        DevicePreview(model: model, dark: true)
                    } else {
                        DevicePreview(model: model, dark: model.darkPreview)
                    }
                }
                .padding(.horizontal, 24)
                .containerRelativeFrame(.vertical) { length, _ in max(model.desktop ? 536 : 624, length) }
            }.scrollBounceBehavior(.basedOnSize)
                .defaultScrollAnchor(.center, for: .alignment)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background {
            ZStack {
                Color(nsColor: .windowBackgroundColor)
                LinearGradient(
                    colors: [
                        model.palette.colors[2].display.opacity(0.15),
                        model.palette.colors[1].display.opacity(0.08),
                    ],
                    startPoint: .topLeading, endPoint: .bottomTrailing)
                Canvas { context, size in
                    for y in stride(from: 0, to: size.height, by: 16) {
                        for x in stride(from: 0, to: size.width, by: 16) {
                            let dot = CGRect(x: x, y: y, width: 1.5, height: 1.5)
                            context.fill(Path(ellipseIn: dot), with: .color(.primary.opacity(0.10)))
                        }
                    }
                }.mask {
                    LinearGradient(
                        colors: [.clear, .white, .white, .clear], startPoint: .top, endPoint: .bottom)
                }
            }
        }
    }

    private var screen: some View {
        Picker("Screen", selection: $model.screen) {
            ForEach(SummitScreen.allCases, id: \.self) { item in
                Text(item.rawValue).tag(item)
            }
        }.labelsHidden().pickerStyle(.segmented).fixedSize()
    }

    private var controls: some View {
        HStack {
            Picker("Device", selection: $model.desktop) {
                Label("iPhone", systemImage: "iphone").tag(false)
                Label("Mac", systemImage: "desktopcomputer").tag(true)
            }.pickerStyle(.segmented).frame(width: 84)
            Picker("Appearance", selection: $model.darkPreview) {
                Label("Light", systemImage: "sun.max.fill").tag(false)
                Label("Dark", systemImage: "moon.fill").tag(true)
            }.pickerStyle(.segmented).frame(width: 78)
            Toggle("Compare", systemImage: "rectangle.split.2x1", isOn: $model.comparing)
                .keyboardShortcut("p", modifiers: [.command, .shift])
                .help("Compare Light and Dark side by side (⇧⌘P)")
            Toggle("Increase Contrast", systemImage: "circle.lefthalf.filled", isOn: $model.increasedContrast)
                .help("Increase Contrast")
            Toggle(
                "Interact", systemImage: model.interacting ? "pause.fill" : "play.fill",
                isOn: $model.interacting
            )
            .help(model.interacting ? "Inspect colors on click" : "Try the controls in Summit")
            .onChange(of: model.interacting) { if model.interacting { model.highlighting = false } }
        }.toggleStyle(.button).labelStyle(.iconOnly).labelsHidden().fixedSize()
    }
}
