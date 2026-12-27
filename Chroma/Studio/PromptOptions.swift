import ChromaCore
import SwiftUI

extension Harmony {
    var name: String {
        switch self {
        case .monochromatic: "Monochromatic"
        case .analogous: "Analogous"
        case .complementary: "Complementary"
        case .triadic: "Triadic"
        }
    }
}

struct PromptOptions: View {
    @Bindable var model: StudioModel

    var body: some View {
        Menu {
            Picker("Harmony", selection: $model.harmony) {
                Text("Automatic").tag(Harmony?.none)
                ForEach(Harmony.allCases, id: \.self) { choice in
                    Text(choice.name).tag(Optional(choice))
                }
            }
            Toggle("Use selected color as base", isOn: $model.useSelectedBase)
            Divider()
            Button("Reset Options") {
                model.harmony = nil
                model.useSelectedBase = false
            }
        } label: {
            Label("Generation Options", systemImage: "slider.horizontal.3")
        }
        .fixedSize()
        .help("Choose a harmony or base for Generate and on-device prompts")
    }
}
