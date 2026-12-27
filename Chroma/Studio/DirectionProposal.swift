import ChromaCore
import Foundation

/// A transient set of alternatives. No image or prompt leaves the input workflow.
struct DirectionProposal: Identifiable {
    let id = UUID()
    let seed: RGB
    let source: Palette?
    let harmony: Harmony?
    let recommended: CreativeDirection?
    let title: String

    init(
        seed: RGB, source: Palette? = nil, harmony: Harmony? = nil,
        recommended: CreativeDirection? = .essential, title: String? = nil
    ) {
        self.seed = seed
        self.source = source
        self.harmony = harmony
        self.recommended = source == nil ? (recommended ?? .essential) : recommended
        self.title = title ?? seed.shadeName
    }

    var treatments: [CreativeDirection?] {
        (source == nil ? [] : [nil]) + CreativeDirection.allCases.map { Optional($0) }
    }

    private func palette(_ direction: CreativeDirection?) -> Palette {
        if direction == nil, let source { return source }
        return BrandFoundations(primary: seed, direction: direction ?? .essential, harmony: harmony).palette
    }

    func resolve(
        _ direction: CreativeDirection?, over original: DesignSystem, locked: Set<Int>, keepPins: Bool
    ) -> DesignSystem {
        var colors = palette(direction).colors
        for index in locked where colors.indices.contains(index) {
            colors[index] = original.foundations.palette.colors[index]
        }
        guard let edited = Palette(colors: colors) else { return original }
        return keepPins ? original.rebased(on: edited) : DesignSystem(palette: edited)
    }
}
