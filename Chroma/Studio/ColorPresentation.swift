import ChromaCore
import SwiftUI

extension RGB {
    var ink: Color { contrastingInk.display }

    var display: Color {
        Color(.sRGB, red: Double(red) / 255, green: Double(green) / 255, blue: Double(blue) / 255)
    }

    /// A short descriptive label for scanning swatches. Hex remains authoritative.
    var shadeName: String {
        let color = OKLCH(self)
        if color.lightness < 0.12 { return "Ink" }
        if color.lightness > 0.975 { return "Snow" }
        guard let hue = color.hue, color.chroma >= 0.025 else {
            switch color.lightness {
            case ..<0.35: return "Charcoal"
            case ..<0.6: return "Graphite"
            case ..<0.82: return "Silver"
            default: return "Mist"
            }
        }
        let family: (String, String, String)
        switch hue {
        case 12..<32: family = ("Garnet", "Vermilion", "Salmon")
        case 32..<55: family = ("Cedar", "Terracotta", "Peach")
        case 55..<85: family = ("Umber", "Amber", "Apricot")
        case 85..<112: family = ("Ochre", "Honey", "Butter")
        case 112..<144: family = ("Olive", "Leaf", "Lime")
        case 144..<166: family = ("Pine", "Emerald", "Mint")
        case 166..<194: family = ("Juniper", "Jade", "Sea Glass")
        case 194..<222: family = ("Petrol", "Lagoon", "Ice")
        case 222..<250: family = ("Marine", "Azure", "Sky")
        case 250..<275: family = ("Midnight", "Cobalt", "Periwinkle")
        case 275..<303: family = ("Indigo", "Iris", "Lavender")
        case 303..<336: family = ("Plum", "Orchid", "Lilac")
        default: family = ("Wine", "Rose", "Blush")
        }
        return color.lightness < 0.41 ? family.0 : color.lightness < 0.77 ? family.1 : family.2
    }
}

extension Palette {
    var suggestedName: String {
        let first = colors[0].shadeName
        let last = colors[4].shadeName
        return first == last ? "\(first) Study" : "\(first) & \(last)"
    }
}
