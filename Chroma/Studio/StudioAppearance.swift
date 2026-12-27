import SwiftUI

/// Private to Chroma. These settings never participate in theme resolution or project history.
struct StudioAppearance: DynamicProperty {
    enum Material: String, CaseIterable {
        case solid = "Solid"
        case frosted = "Frosted"
        case glass = "Glass"
        case clear = "Clear"
    }

    @AppStorage("studio.material") var material: Material = .frosted
    @AppStorage("studio.visibility") var visibility = 0.7
    @AppStorage("studio.lighting") var lighting = 0.0
    @AppStorage("studio.glow") var glow = 0.35
    @AppStorage("studio.grid") var grid = true
    @Environment(\.accessibilityReduceTransparency) var reduceTransparency

    var effectiveMaterial: Material { reduceTransparency ? .solid : material }

    func reset() {
        $material.wrappedValue = .frosted
        $visibility.wrappedValue = 0.7
        $lighting.wrappedValue = 0
        $glow.wrappedValue = 0.35
        $grid.wrappedValue = true
    }
}
