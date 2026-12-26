import ChromaIntelligence
import SwiftUI

struct PreviewPanel: View {
    @Bindable var model: StudioModel
    @Binding var settings: Bool
    private var comparing: Bool { model.comparing }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Picker("Screen", selection: $settings) {
                    Text("Explore").tag(false)
                    Text("Settings").tag(true)
                }.pickerStyle(.segmented).labelsHidden().fixedSize()
                Spacer()
                Picker("Appearance", selection: $model.darkPreview) {
                    Label("Light", systemImage: "sun.max.fill").tag(false)
                    Label("Dark", systemImage: "moon.fill").tag(true)
                }
                .labelsHidden().labelStyle(.iconOnly).pickerStyle(.segmented).frame(width: 78)
                Toggle("Compare", systemImage: "rectangle.split.2x1", isOn: $model.comparing)
                    .labelStyle(.iconOnly).toggleStyle(.button)
                    .keyboardShortcut("p", modifiers: [.command, .shift])
                    .help("Compare Light and Dark side by side (⇧⌘P)")
                Toggle(
                    "Increase Contrast", systemImage: "circle.lefthalf.filled", isOn: $model.increasedContrast
                )
                .toggleStyle(.button).labelStyle(.iconOnly).help("Increase Contrast")
            }.padding(12)
            ScrollView([.horizontal, .vertical]) {
                HStack(spacing: 28) {
                    if comparing {
                        DevicePreview(model: model, dark: false, settings: settings)
                        DevicePreview(model: model, dark: true, settings: settings)
                    } else {
                        DevicePreview(model: model, dark: model.darkPreview, settings: settings)
                    }
                }
                .padding(.horizontal, 24)
                .containerRelativeFrame(.vertical) { length, _ in max(606, length) }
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
}
