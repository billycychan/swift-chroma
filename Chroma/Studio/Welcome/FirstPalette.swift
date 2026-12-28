import ChromaCore

/// A local draft. Partial hex edits keep the last complete palette on screen.
struct FirstPalette {
    static let starters = [
        RGB(red: 91, green: 69, blue: 213),
        RGB(red: 15, green: 110, blue: 219),
        RGB(red: 0, green: 131, blue: 117),
        RGB(red: 240, green: 169, blue: 44),
        RGB(red: 221, green: 79, blue: 51),
        RGB(red: 182, green: 45, blue: 113),
    ]

    private(set) var system: DesignSystem
    var hex: String {
        didSet {
            if let color = RGB(userInput: hex), color != seed {
                system = Self.theme(color)
            }
        }
    }

    init(seed: RGB = starters[0]) {
        hex = seed.hex
        system = Self.theme(seed)
    }

    var seed: RGB { system.foundations[.primary] }
    var valid: Bool { RGB(userInput: hex) != nil }

    private static func theme(_ seed: RGB) -> DesignSystem {
        DesignSystem(foundations: BrandFoundations(primary: seed, direction: .expressive))
    }

    var proposal: DirectionProposal? {
        guard valid else { return nil }
        return DirectionProposal(
            seed: seed, recommended: .expressive, title: system.foundations.palette.suggestedName)
    }
}

enum WelcomeMode {
    case firstLaunch, replay

    init?(completed: Bool, revisiting: Bool) {
        if revisiting { self = .replay } else if !completed { self = .firstLaunch } else { return nil }
    }

    @MainActor func finish(_ proposal: DirectionProposal?, in model: StudioModel, increasedContrast: Bool)
        -> StudioSheet?
    {
        guard let proposal else { return nil }
        switch self {
        case .firstLaunch:
            model.accept(proposal, direction: proposal.recommended, keepLocks: false, keepPins: false)
            model.comparing = true
            model.increasedContrast = increasedContrast
            return nil
        case .replay:
            return .welcomeReview(proposal)
        }
    }
}
