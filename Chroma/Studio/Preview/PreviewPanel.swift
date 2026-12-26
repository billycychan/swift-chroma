import ChromaIntelligence
import SwiftUI

struct PreviewPanel: View {
    @Bindable var model: StudioModel
    @Binding var settings: Bool
    let comparing: Bool
    let action: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Label(comparing ? "Light & Dark" : "iOS Preview", systemImage: "iphone").font(.headline)
                Spacer()
                if comparing {
                    Button("Done", action: action).keyboardShortcut(.cancelAction)
                } else {
                    Picker("Appearance", selection: $model.darkPreview) {
                        Label("Light", systemImage: "sun.max.fill").tag(false)
                        Label("Dark", systemImage: "moon.fill").tag(true)
                    }
                    .labelsHidden().labelStyle(.iconOnly).pickerStyle(.segmented).frame(width: 94)
                    Button("Compare", systemImage: "rectangle.split.2x1", action: action)
                        .labelStyle(.iconOnly)
                        .keyboardShortcut("p", modifiers: [.command, .shift])
                        .help("Compare Light and Dark side by side (⇧⌘P)")
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 19)
            ScrollView {
                HStack(spacing: 28) {
                    if comparing {
                        DevicePreview(model: model, dark: false, settings: settings)
                        DevicePreview(model: model, dark: true, settings: settings)
                    } else {
                        DevicePreview(model: model, dark: model.darkPreview, settings: settings)
                    }
                }
                .containerRelativeFrame(.vertical) { length, _ in max(606, length) }
                .frame(maxWidth: .infinity)
            }.scrollBounceBehavior(.basedOnSize)
            VStack(spacing: 12) {
                Picker("Example app screen", selection: $settings) {
                    Text("Explore").tag(false)
                    Text("Settings").tag(true)
                }.pickerStyle(.segmented).labelsHidden().frame(width: 228)
                Label("Click an interface element to edit its color", systemImage: "cursorarrow.click")
                    .font(.callout).foregroundStyle(.secondary)
            }.padding(.bottom, 22)
        }
        .background {
            ZStack {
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

#Preview("Compare settings") {
    PreviewPanel(
        model: StudioModel(provider: ApplePaletteProvider()), settings: .constant(true), comparing: true
    ) {}
    .frame(width: 648, height: 744)
}

#Preview("Compare trails") {
    PreviewPanel(
        model: StudioModel(provider: ApplePaletteProvider()), settings: .constant(false), comparing: true
    ) {}
    .frame(width: 648, height: 744)
}
