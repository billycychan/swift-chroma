import ChromaIntelligence
import SwiftUI

struct PreviewPanel: View {
    @Bindable var model: StudioModel
    @State private var zoom = Zoom.fit
    @State private var narrow = false

    private enum Zoom: String, CaseIterable {
        case fit = "Fit"
        case actual = "100%"
        case large = "125%"

        func scale(fitting space: CGSize, content: CGSize) -> CGFloat {
            switch self {
            case .fit:
                max(0.4, min(1, (space.width - 32) / content.width, (space.height - 24) / content.height))
            case .actual: 1
            case .large: 1.25
            }
        }
    }

    private var style = StudioAppearance()

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    Picker("Canvas", selection: $model.canvas) {
                        ForEach(StudioCanvas.allCases, id: \.self) { canvas in
                            Text(canvas.rawValue).tag(canvas)
                        }
                    }
                    .labelsHidden().pickerStyle(.segmented).fixedSize()
                    Spacer(minLength: 0)
                    scenePicker
                    if model.canvas == .summit {
                        Spacer(minLength: 0)
                        summitControls
                    }
                }
                controls
            }
            .controlSize(narrow ? .small : .regular)
            .padding(.horizontal, narrow ? 8 : 12).padding(.vertical, 10)
            .background { StudioPanel() }
            Divider()
            if model.canvas == .gallery {
                galleryInspection
                GalleryCanvas(model: model)
            } else {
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
        }
        .frame(maxWidth: .infinity)
        .onGeometryChange(for: Bool.self) {
            $0.size.width < 460
        } action: {
            narrow = $0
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
            let content = CGSize(width: width, height: device.height)
            let scale = zoom.scale(fitting: space.size, content: content)
            ScrollViewReader { proxy in
                ScrollView([.horizontal, .vertical]) {
                    HStack(spacing: 24) {
                        if model.comparing {
                            DevicePreview(model: model, dark: false).id(false)
                            DevicePreview(model: model, dark: true).id(true)
                        } else {
                            DevicePreview(model: model, dark: model.darkPreview)
                        }
                    }
                    .frame(width: width, height: device.height)
                    .scaleEffect(scale)
                    .frame(width: width * scale, height: device.height * scale)
                    .padding(.horizontal, 16).padding(.vertical, 12)
                }
                .scrollBounceBehavior(.basedOnSize)
                .defaultScrollAnchor(.center, for: .alignment)
                .onChange(of: model.appearance) {
                    if model.comparing && width * scale > space.size.width {
                        proxy.scrollTo(model.darkPreview, anchor: .top)
                    }
                }
                .frame(width: space.size.width, height: space.size.height)
            }
        }
    }

    @ViewBuilder private var scenePicker: some View {
        if model.canvas == .gallery {
            Picker(
                "Scenario",
                selection: Binding(
                    get: { model.gallery.scenario },
                    set: { scenario in
                        model.gallery.scenario = scenario
                        model.gallery.reveal = nil
                        model.clearGalleryInspection()
                    })
            ) {
                ForEach(GalleryScenario.allCases, id: \.self) { scenario in
                    Text(scenario.rawValue).tag(scenario)
                }
            }.labelsHidden().fixedSize()
        } else {
            ViewThatFits(in: .horizontal) {
                screen.pickerStyle(.segmented).fixedSize()
                screen.pickerStyle(.menu).fixedSize()
            }
        }
    }

    private var galleryInspection: some View {
        HStack(spacing: 6) {
            if let token = model.gallery.activeToken, model.gallery.scenario.scene.roles.contains(token) {
                Text(token.rawValue).font(.caption.monospaced())
            }
            if model.gallery.highlighting {
                Button("Clear Inspection", systemImage: "xmark.circle.fill") {
                    model.clearGalleryInspection()
                }
                .keyboardShortcut(.cancelAction)
                .labelStyle(.iconOnly)
                .buttonStyle(.plain)
                .help("Clear inspection (Esc)")
            }
        }
        .frame(height: 21)
        .padding(.top, 3)
    }

    private var screen: some View {
        Picker("Screen", selection: $model.screen) {
            ForEach(SummitScreen.allCases, id: \.self) { item in
                Text(item.rawValue).tag(item)
            }
        }.labelsHidden()
    }

    private var controls: some View {
        HStack(spacing: 8) {
            if model.canvas == .summit {
                Picker("Device", selection: $model.desktop) {
                    Label("iPhone", systemImage: "iphone").tag(false)
                    Label("Mac", systemImage: "desktopcomputer").tag(true)
                }.pickerStyle(.segmented).frame(width: 82).labelStyle(.iconOnly)
                Spacer(minLength: 0)
            }
            Picker("Appearance", selection: $model.darkPreview) {
                Label("Light", systemImage: "sun.max.fill").tag(false)
                Label("Dark", systemImage: "moon.fill").tag(true)
            }.pickerStyle(.segmented).frame(width: 78).labelStyle(.iconOnly)
            Toggle(isOn: $model.comparing) {
                if narrow {
                    Image(systemName: "rectangle.split.2x1")
                } else {
                    Label("Compare", systemImage: "rectangle.split.2x1")
                }
            }
            .accessibilityLabel("Compare light and dark")
            .keyboardShortcut("p", modifiers: [.command, .shift])
            .help("Compare Light and Dark side by side (⇧⌘P)")
            Toggle("Increase Contrast", systemImage: "circle.lefthalf.filled", isOn: $model.increasedContrast)
                .labelStyle(.iconOnly).help("Preview increased contrast")
            if model.canvas == .summit {
                Spacer(minLength: 0)
                Picker("Preview zoom", selection: $zoom) {
                    ForEach(Zoom.allCases, id: \.self) { size in Text(size.rawValue).tag(size) }
                }.fixedSize().help("Fit the device or zoom in and scroll")
            }
        }.toggleStyle(.button).labelsHidden()
    }

    private var summitControls: some View {
        HStack(spacing: 5) {
            Button(
                model.interacting ? "Pause" : "Play",
                systemImage: model.interacting ? "pause.fill" : "play.fill"
            ) {
                model.interacting.toggle()
            }
            .fixedSize()
            .help(
                model.interacting
                    ? "Pause to inspect colors" : "Interact with Summit without changing your theme")
            Menu("Preview states", systemImage: "rectangle.stack") {
                ForEach(SummitExample.allCases, id: \.self) { state in
                    Button(state.rawValue) { model.showExample(state) }
                }
            }.labelStyle(.iconOnly).menuIndicator(.hidden).fixedSize()
                .help("Preview a Summit state")
        }
    }
}
