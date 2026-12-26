import ChromaCore

enum CopyFormat: String, CaseIterable {
    case hex = "Hex"
    case swiftUI = "SwiftUI"
    case uiColor = "UIColor"

    func value(_ color: RGB) -> String {
        let components =
            "red: \(color.red) / 255.0, green: \(color.green) / 255.0, blue: \(color.blue) / 255.0"
        switch self {
        case .hex: return color.hex
        case .swiftUI: return "Color(.sRGB, \(components))"
        case .uiColor: return "UIColor(\(components), alpha: 1)"
        }
    }
}
