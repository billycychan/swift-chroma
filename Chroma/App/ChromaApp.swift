import ChromaIntelligence
import SwiftUI

@main
struct ChromaApp: App {
    @AppStorage("studio.scheme") private var scheme = StudioScheme.system
    private let provider = ApplePaletteProvider()

    var body: some Scene {
        Window("Chroma", id: "studio") {
            StudioView(
                provider: provider, startup: PreviewDefaults(),
                packages: PackageBookmarks(defaults: .standard)
            )
            .preferredColorScheme(scheme.scheme)
        }
        .defaultSize(width: 1190, height: 810)
        .windowResizability(.contentMinSize)
        .commands { WelcomeCommands() }

        Settings {
            StudioSettings(provider: provider)
                .preferredColorScheme(scheme.scheme)
        }
    }
}
