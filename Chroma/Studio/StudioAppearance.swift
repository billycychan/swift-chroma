import SwiftUI

/// Private to Chroma. These settings never participate in theme resolution or project history.
struct StudioAppearance: DynamicProperty {
    enum Material: String, CaseIterable {
        case solid = "Solid"
        case frosted = "Frosted"
        case glass = "Glass"
        case clear = "Clear"
    }

    @AppStorage("studio.neutral") var neutral = false
    @AppStorage("studio.material") var material: Material = .frosted
    @AppStorage("studio.visibility") private var storedVisibility = 0.7
    var visibility: Double {
        get { storedVisibility.isFinite ? min(1, max(0, storedVisibility)) : 0.7 }
        nonmutating set { storedVisibility = newValue }
    }
    @AppStorage("studio.lighting") private var storedLighting = 0.0
    var lighting: Double {
        get { storedLighting.isFinite ? min(1, max(-1, storedLighting)) : 0.0 }
        nonmutating set { storedLighting = newValue }
    }
    @AppStorage("studio.glow") private var storedGlow = 0.35
    var glow: Double {
        get { storedGlow.isFinite ? min(1, max(0, storedGlow)) : 0.35 }
        nonmutating set { storedGlow = newValue }
    }
    @AppStorage("studio.grid") var grid = true
    @Environment(\.accessibilityReduceTransparency) var reduceTransparency

    struct Style {
        let material: Material
        let glow: Double
        let grid: Bool

        func resolved(neutral: Bool, reduceTransparency: Bool) -> Self {
            if neutral { return Self(material: .solid, glow: 0, grid: false) }
            if reduceTransparency { return Self(material: .solid, glow: glow, grid: grid) }
            return self
        }
    }

    var isDefault: Bool {
        !neutral && material == .frosted && visibility == 0.7 && lighting == 0 && glow == 0.35 && grid
    }

    var effective: Style {
        Style(material: material, glow: glow, grid: grid)
            .resolved(neutral: neutral, reduceTransparency: reduceTransparency)
    }

    var effectiveMaterial: Material { effective.material }

    func reset() {
        $neutral.wrappedValue = false
        $material.wrappedValue = .frosted
        visibility = 0.7
        lighting = 0
        glow = 0.35
        $grid.wrappedValue = true
    }
}
