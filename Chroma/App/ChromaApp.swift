import ChromaIntelligence
import SwiftUI

@main
struct ChromaApp: App {
    var body: some Scene {
        Window("Chroma", id: "studio") {
            StudioView(provider: ApplePaletteProvider())
        }
        .defaultSize(width: 1190, height: 810)
        .windowResizability(.contentMinSize)
        .commands { WelcomeCommands() }

        Settings {
            StudioAppearanceControls()
        }
    }
}
