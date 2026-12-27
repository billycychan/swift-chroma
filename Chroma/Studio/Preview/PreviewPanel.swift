import ChromaIntelligence
import SwiftUI

struct PreviewPanel: View {
    @Bindable var model: StudioModel
    private var style = StudioAppearance()

    var body: some View {
        VStack(spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    screen
                    controls
                }
                VStack {
                    screen
                    controls
                }
            }
            .padding(9)
            .background { StudioPanel(radius: 17) }
            .padding(.horizontal, 12).padding(.top, 10)
            if let example = model.example {
                Button {
                    model.stopHighlighting()
                } label: {
                    Label(
                        "Return to \(example.desktop ? "Mac" : "iPhone") · \(example.screen.rawValue)",
                        systemImage: "arrow.uturn.backward")
                }
                .keyboardShortcut(.cancelAction)
                .help("Return to your Summit session (Esc)")
                .padding(.top, 8)
            }
            devices
        }
        .background {
            let canvas = style.effective
            LinearGradient(
                colors: [
                    model.palette.colors[2].display.opacity(canvas.glow * 0.42),
                    model.palette.colors[1].display.opacity(canvas.glow * 0.23),
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing)
            if canvas.grid {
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

    private var devices: some View {
        GeometryReader { space in
            let device = model.desktop ? CGSize(width: 590, height: 496) : CGSize(width: 298, height: 582)
            let width = model.comparing ? device.width * 2 + 24 : device.width
            let scale = max(
                0.40, min(1, (space.size.width - 34) / width, (space.size.height - 26) / device.height))
            ScrollView([.horizontal, .vertical]) {
                HStack(spacing: 24) {
                    if model.comparing {
                        DevicePreview(model: model, dark: false)
                        DevicePreview(model: model, dark: true)
                    } else {
                        DevicePreview(model: model, dark: model.darkPreview)
                    }
                }
                .scaleEffect(scale)
                .frame(width: width * scale, height: device.height * scale)
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
            .scrollBounceBehavior(.basedOnSize)
            .defaultScrollAnchor(.center, for: .alignment)
            .frame(width: space.size.width, height: space.size.height)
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
            if model.interacting {
                Button("Pause", systemImage: "pause.fill") { model.interacting = false }
                    .help("Pause to inspect colors")
            } else {
                Menu("Preview states", systemImage: "rectangle.stack") {
                    ForEach(SummitExample.allCases, id: \.self) { state in
                        Button(state.rawValue) { model.showExample(state) }
                    }
                    Divider()
                    Button("Play", systemImage: "play.fill") { model.interacting = true }
                }.help("Show an example or play with Summit controls")
            }
        }.toggleStyle(.button).labelStyle(.iconOnly).labelsHidden().fixedSize()
    }
}
