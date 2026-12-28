import SwiftUI

extension FocusedValues {
    @Entry var showWelcome: Binding<Bool>?
}

struct WelcomeCommands: Commands {
    @FocusedValue(\.showWelcome) private var showWelcome

    var body: some Commands {
        CommandGroup(after: .help) {
            Button("Welcome to Chroma") { showWelcome?.wrappedValue = true }.disabled(showWelcome == nil)
        }
    }
}
