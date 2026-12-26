import AppKit
import ChromaCore
import SwiftUI

struct ScreenColorButton: View {
    var willSample: () -> Void = {}
    let apply: (RGB) -> Void
    @State private var failed = false
    @State private var sampling = false

    var body: some View {
        Button("Pick Screen Color", systemImage: "eyedropper") {
            willSample()
            sampling = true
        }
        .labelStyle(.iconOnly)
        .help("Pick a color from the screen (⇧⌘I)")
        .keyboardShortcut("i", modifiers: [.command, .shift])
        .disabled(sampling)
        .task(id: sampling) {
            guard sampling else { return }
            defer { sampling = false }
            guard let sample = await NSColorSampler().sample(), !Task.isCancelled else { return }
            guard let color = RGB(screenColor: sample) else {
                failed = true
                return
            }
            apply(color)
        }
        .alert("Couldn’t convert the sampled color to sRGB", isPresented: $failed) {
            Button("OK", role: .cancel) {}
        }
    }
}

extension RGB {
    init?(screenColor: NSColor) {
        guard let color = screenColor.usingColorSpace(.sRGB) else { return nil }
        func channel(_ value: CGFloat) -> UInt8 {
            UInt8((min(max(value, 0), 1) * 255).rounded())
        }
        self.init(
            red: channel(color.redComponent), green: channel(color.greenComponent),
            blue: channel(color.blueComponent))
    }
}
