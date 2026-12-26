import ChromaIntelligence
import SwiftUI

@main
struct ChromaApp: App {
    var body: some Scene {
        Window("Chroma", id: "studio") {
            StudioView(provider: ApplePaletteProvider())
        }
        .defaultSize(width: 900, height: 560)
        .windowResizability(.contentMinSize)
    }
}
