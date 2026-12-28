import ChromaCore
import ChromaIntelligence
import Foundation
import Testing

@testable import Chroma

/// Deliberately ignores cancellation so the test controls the order of all completions.
private struct ControlledProvider: PaletteIntentProvider {
    typealias Response = CheckedContinuation<PaletteIntent, any Error>
    let availability: IntelligenceAvailability
    let requests = AsyncStream.makeStream(of: Response.self)

    init(_ availability: IntelligenceAvailability = .available) {
        self.availability = availability
    }

    func generateIntent(for prompt: String) async throws -> PaletteIntent {
        try await withCheckedThrowingContinuation { continuation in
            requests.continuation.yield(continuation)
        }
    }
}

@MainActor
struct StudioModelTests {
    private let intent = PaletteIntent(base: HSL(Palette.sample.colors[1]), harmony: .triadic)

    @Test
    func examplesProtectCustomDraftsAndRequireExplicitSubmission() throws {
        let model = StudioModel(provider: ControlledProvider())
        let first = try #require(StudioModel.promptExamples.first)
        let second = try #require(StudioModel.promptExamples.dropFirst().first)
        model.usePromptExample(first)
        model.usePromptExample(second)
        #expect(model.prompt == second)
        model.prompt += " at dusk"
        let custom = model.prompt
        model.usePromptExample(first)
        #expect(model.prompt == custom)
        model.usePromptExample(first, replacingDraft: true)
        #expect(model.prompt == first && !model.isGenerating)
        #expect(model.palette == .sample)

        let offline = StudioModel(provider: ControlledProvider(.unavailable(.disabled)))
        offline.usePromptExample(first)
        #expect(offline.prompt.isEmpty)
    }

    @Test
    func examplesLeavePendingRequestsAloneAndClearOldErrors() async throws {
        let provider = ControlledProvider()
        var requests = provider.requests.stream.makeAsyncIterator()
        let model = StudioModel(provider: provider)
        let first = try #require(StudioModel.promptExamples.first)
        let second = try #require(StudioModel.promptExamples.dropFirst().first)
        model.usePromptExample(first)
        let pending = try #require(model.submit())
        let request = try #require(await requests.next())
        model.usePromptExample(second)
        #expect(model.prompt == first && !pending.isCancelled)
        request.resume(throwing: IntentError.refused)
        await pending.value
        #expect(model.failure == .refused)
        model.usePromptExample(second)
        #expect(model.failure == nil && model.prompt == second)
        #expect(!model.isGenerating)
    }

    @Test
    func manualGenerationDoesNotRequireIntelligence() {
        let provider = ControlledProvider(.unavailable(.disabled))
        let a = StudioModel(provider: provider)
        let b = StudioModel(provider: provider)
        a.prompt = "Winter"
        #expect(a.submit() == nil)
        #expect(a.palette == .sample)
        for _ in 0...360 {
            let previous = a.palette
            a.selection = 4
            a.generate()
            b.generate()
            #expect(a.palette != previous)
            #expect(a.palette == b.palette)
            #expect(a.selection == 0)
        }
    }

    @Test
    func newerRequestOwnsTheProgressAndSelection() async throws {
        let provider = ControlledProvider()
        var requests = provider.requests.stream.makeAsyncIterator()
        let model = StudioModel(provider: provider)
        model.prompt = "  \n"
        #expect(model.submit() == nil)
        model.prompt = "Peach"
        model.selection = 4
        let first = try #require(model.submit())
        let a = try #require(await requests.next())
        model.prompt = "Ocean"
        let second = try #require(model.submit())
        let b = try #require(await requests.next())
        a.resume(throwing: IntentError.refused)
        await first.value
        #expect(first.isCancelled)
        #expect(model.failure == nil)
        #expect(model.isGenerating)
        #expect(model.selection == 4)
        b.resume(returning: intent)
        await second.value
        #expect(model.palette == Palette(intent: intent))
        #expect(model.selection == 0)
        #expect(!model.isGenerating)
    }

    @Test(arguments: [true, false])
    func lateSuccessAfterCancellationIsIgnored(manual: Bool) async throws {
        let provider = ControlledProvider()
        var requests = provider.requests.stream.makeAsyncIterator()
        let model = StudioModel(provider: provider)
        model.prompt = "Dusk"
        let task = try #require(model.submit())
        let response = try #require(await requests.next())
        if manual { model.generate() } else { model.cancel() }
        let expected = model.palette
        response.resume(returning: intent)
        await task.value
        #expect(task.isCancelled)
        #expect(model.palette == expected)
        #expect(!model.isGenerating)
        #expect(model.failure == nil)
    }

    @Test(arguments: [IntentError.refused, .invalidResponse, .generationFailed])
    func failurePreservesPreviousWork(_ failure: IntentError) async throws {
        let provider = ControlledProvider()
        var requests = provider.requests.stream.makeAsyncIterator()
        let model = StudioModel(provider: provider)
        model.prompt = "Autumn"
        model.selection = 3
        let task = try #require(model.submit())
        let response = try #require(await requests.next())
        response.resume(throwing: failure)
        await task.value
        #expect(model.palette == .sample)
        #expect(model.selection == 3)
        #expect(model.failure == failure)
        #expect(!model.isGenerating)
    }
}

extension StudioModelTests {
    @Test
    func editsFollowReorderingAndLocksSurviveGeneration() throws {
        let model = StudioModel(provider: ControlledProvider())
        let edited = try #require(RGB(hex: "BE1234"))
        model.edit(edited)
        model.toggleLock(0)
        model.move(0, by: 1)
        #expect(model.selected == edited)
        #expect(model.locked == [1])
        model.generate()
        #expect(model.palette.colors[1] == edited)
        for index in [0, 2, 3, 4] { model.toggleLock(index) }
        let before = model.palette
        model.generate()
        model.prompt = "A bright afternoon"
        #expect(!model.canSubmit)
        #expect(model.palette == before)
        #expect(Palette(colors: []) == nil)
    }

    @Test
    func undoRestoresSelectionAndLock() {
        let model = StudioModel(provider: ControlledProvider())
        model.toggleLock(0)
        let manager = UndoManager()
        model.undoManager = manager
        manager.groupsByEvent = false
        manager.beginUndoGrouping()
        model.move(0, by: 1)
        manager.endUndoGrouping()
        manager.undo()
        #expect(model.palette == .sample)
        #expect(model.selection == 0)
        #expect(model.locked == [0])
        manager.redo()
        #expect(model.selection == 1)
        #expect(model.locked == [1])
    }
}

extension StudioModelTests {
    @Test
    func explicitPromptChoicesAreCapturedAtSubmission() async throws {
        let provider = ControlledProvider()
        var requests = provider.requests.stream.makeAsyncIterator()
        let model = StudioModel(provider: provider)
        model.prompt = "Sunset with #fda020, please"
        model.harmony = .complementary
        let pending = try #require(model.submit())
        model.prompt = "Change the next request"
        model.harmony = .monochromatic
        let reply = try #require(await requests.next())
        reply.resume(returning: intent)
        await pending.value
        let base = try #require(RGB(hex: "FDA020"))
        #expect(model.palette == Palette(intent: PaletteIntent(base: HSL(base), harmony: .complementary)))
        model.selection = 1
        model.useSelectedBase = true
        #expect(model.promptBase == model.selected)
    }
}

extension StudioModelTests {
    @Test
    func customRolesFollowTheDocumentWhileAutomaticRolesFollowSwatches() {
        let model = StudioModel(provider: ControlledProvider())
        let chosen = model.palette.colors[4]
        model.setColor(chosen, for: .accent, dark: true)
        model.selection = 1
        model.edit(.black)
        model.move(1, by: 1)
        model.toggleLock(2)
        var expected = DesignSystem(palette: model.palette)
        expected.set(.color(chosen), for: .actionPrimary, in: .dark)
        #expect(model.system == expected)
        #expect(model.theme[.accent, dark: true] == chosen)
        #expect(model.theme[.onAccent, dark: true] == chosen.contrastingInk)
        model.resetTheme()
        #expect(model.system == DesignSystem(palette: model.palette))
        model.setColor(chosen, for: .accent, dark: true)
        model.generate()
        #expect(model.system == DesignSystem(palette: model.palette))
    }

    @Test
    func themeResetOnlyClearsTheFiveStandardPairsAndUndoesTogether() {
        let model = StudioModel(provider: ControlledProvider())
        model.selection = 2
        model.toggleLock(2)
        model.setToken(.color(.white), for: .brandPrimary, in: .light)
        model.setToken(.system, for: .surfacePrimary, in: .dark)
        model.setToken(.color(.black), for: .surfaceCard, in: .lightHigh)
        model.setToken(.color(.white), for: .actionPrimary, in: .darkHigh)
        let preserved = model.system
        #expect(!model.canResetTheme)
        model.resetTheme()
        #expect(model.system == preserved)

        // Even a pin matching the automatic reference must enable Reset.
        model.setToken(.system, for: .textPrimary, in: .dark)
        #expect(model.canResetTheme)
        model.resetTheme()
        #expect(model.system == preserved)

        for role in ThemeRole.allCases {
            model.setColor(.black, for: role, dark: false)
            model.setColor(.white, for: role, dark: true)
        }
        let before = model.system
        let manager = UndoManager()
        manager.groupsByEvent = false
        model.undoManager = manager
        manager.beginUndoGrouping()
        model.resetTheme()
        manager.endUndoGrouping()
        #expect(model.system == preserved)
        #expect(!model.canResetTheme)
        #expect(model.selection == 2 && model.locked == [2])
        manager.undo()
        #expect(model.system == before)
        manager.redo()
        #expect(model.system == preserved)
    }

    @Test
    func themeSelectionShowsTheCorrespondingStandardTokenEvenFromHighContrast() {
        let model = StudioModel(provider: ControlledProvider())
        let before = model.system
        for role in ThemeRole.allCases {
            for dark in [false, true] {
                model.appearance = dark ? .lightHigh : .darkHigh
                model.inspectThemeRole(role, dark: dark)
                #expect(model.inspectedToken == role.token)
                #expect(model.appearance == (dark ? .dark : .light))
                #expect(model.system == before)
            }
        }
    }

    @Test
    func editingSystemSamplesRequiresAChangedRGBValue() throws {
        let model = StudioModel(provider: ControlledProvider())
        model.setToken(.system, for: .textPrimary, in: .darkHigh)
        // A desktop sample can differ from the representative value used by the five-role table.
        let desktop = RGB(red: 170, green: 187, blue: 204)
        for (mode, sample) in [
            (Appearance.light, model.theme[.primaryText, dark: false]), (.darkHigh, desktop),
        ] {
            let source = ColorEditSource(original: sample, tokenValue: model.system[.textPrimary, mode])
            #expect(source.colorToApply(hex: sample.hex) == nil)
            #expect(source.colorToApply(hex: String(sample.hex.dropFirst()).lowercased()) == nil)
            #expect(source.colorToApply(hex: "invalid") == nil)

            let changed = try #require(source.colorToApply(hex: "#123456"))
            let before = model.system
            let manager = UndoManager()
            manager.groupsByEvent = false
            model.undoManager = manager
            manager.beginUndoGrouping()
            model.setToken(.color(changed), for: .textPrimary, in: mode)
            manager.endUndoGrouping()
            #expect(model.system[.textPrimary, mode] == .color(changed))
            manager.undo()
            #expect(model.system == before)
        }
    }

    @Test
    func matchingGeneratedRGBStillAllowsAnExplicitPin() throws {
        let model = StudioModel(provider: ControlledProvider())
        let color = model.system.preview(.actionPrimary, .light)
        let source = ColorEditSource(original: color, tokenValue: model.system[.actionPrimary, .light])
        let chosen = try #require(source.colorToApply(hex: color.hex))
        model.setToken(.color(chosen), for: .actionPrimary, in: .light)
        #expect(model.system.isOverridden(.actionPrimary, .light))
        #expect(model.system[.actionPrimary, .light] == .color(color))
    }

    @Test
    func directionReviewAlwaysStartsWithAnAvailableTreatment() {
        let brand = DirectionProposal(seed: .black, recommended: nil)
        #expect(brand.recommended == .essential)
        #expect(!brand.treatments.contains(nil))
        let original = DirectionProposal(seed: .black, source: .sample, recommended: nil)
        #expect(original.recommended == nil)
        let prompt = DirectionProposal(seed: .black, source: .sample, recommended: .tonal)
        #expect(prompt.recommended == .tonal)
        for proposal in [brand, original, prompt] {
            #expect(proposal.treatments.contains(proposal.recommended))
            #expect(proposal.treatments.compactMap { $0 } == CreativeDirection.allCases)
        }
    }

    @Test
    func pairLabUsesUnroundedTargetsAndTracksEstimateChanges() throws {
        let system = DesignSystem(palette: .sample)
        for minimum in [3.0, 4.5] {
            let check = try #require(
                system.contrastChecks.first { $0.minimum == minimum && $0.confidence == .previewEstimate })
            var pair = PairDraft(check, in: system)
            pair.foreground = RGB(red: 119, green: 118, blue: 124)
            pair.background = .white
            let ratio = try #require(pair.evaluation.ratio)
            #expect(ratio >= 4.495 && ratio < 4.5)
            #expect(pair.evaluation.passes == (minimum == 3))
            #expect(pair.check.confidence == .previewEstimate)
            if minimum == 4.5 { #expect(pair.evaluation.ratioText == "<4.50∶1") }
        }
    }

    @Test
    func pairLabPreservesUnchangedSystemReferencesAndScopesEditsToTheReportRow() throws {
        let model = StudioModel(provider: ControlledProvider())
        model.setToken(.system, for: .textPrimary, in: .darkHigh)
        let original = model.system
        for check in original.contrastChecks {
            #expect(PairDraft(check, in: original).result == original)
        }
        let check = try #require(
            original.contrastChecks.first {
                $0.foreground == .textPrimary && $0.background == .surfaceCard && $0.appearance == .darkHigh
            })
        var pair = PairDraft(check, in: original)
        pair.background = pair.background.contrastingInk
        var expected = original
        expected.set(.color(pair.background), for: .surfaceCard, in: .darkHigh)
        #expect(pair.result == expected)
        #expect(model.system == original)
    }

    @Test
    func comparisonAndSavedAppearancesUndoAsSingleChanges() {
        let model = StudioModel(provider: ControlledProvider())
        let initial = model.theme
        var comparison = initial
        comparison[.primaryText, dark: true] = .white
        comparison[.surface, dark: true] = .black
        comparison[.accent, dark: true] = model.palette.colors[0]
        comparison[.onAccent, dark: true] = .white
        let manager = UndoManager()
        manager.groupsByEvent = false
        model.undoManager = manager
        manager.beginUndoGrouping()
        model.updateSystem(model.comparisonDraft(comparison), action: "Change Contrast Colors")
        manager.endUndoGrouping()
        #expect(model.theme == comparison)
        manager.undo()
        #expect(model.theme == initial)
        manager.redo()
        #expect(model.theme == comparison)
        manager.beginUndoGrouping()
        model.load(.sample, title: "Original")
        manager.endUndoGrouping()
        #expect(model.theme == initial)
        manager.undo()
        #expect(model.theme == comparison)
        manager.beginUndoGrouping()
        model.load(.sample, title: "Saved", theme: comparison)
        manager.endUndoGrouping()
        #expect(model.title == "Saved")
        #expect(model.theme == comparison)
    }

    @Test
    func choosingAThemeColorSupersedesPendingSuggestions() async throws {
        let provider = ControlledProvider()
        let model = StudioModel(provider: provider)
        var requests = provider.requests.stream.makeAsyncIterator()
        model.prompt = "Spring"
        let task = try #require(model.submit())
        let response = try #require(await requests.next())
        model.setColor(.black, for: .background, dark: true)
        response.resume(returning: intent)
        await task.value
        #expect(task.isCancelled)
        #expect(model.palette == .sample)
        #expect(model.theme[.background, dark: true] == .black)
    }

    @Test
    func singleColorSnippetsPreserveAllBytes() {
        let color = RGB(red: 1, green: 127, blue: 255)
        #expect(CopyFormat.hex.value(color) == "#017FFF")
        #expect(
            CopyFormat.swiftUI.value(color)
                == "Color(.sRGB, red: 1 / 255.0, green: 127 / 255.0, blue: 255 / 255.0)")
        #expect(
            CopyFormat.uiColor.value(color)
                == "UIColor(red: 1 / 255.0, green: 127 / 255.0, blue: 255 / 255.0, alpha: 1)")
    }
}

extension StudioModelTests {
    @Test
    func brandReplacesPaletteAndUndoRestoresLocks() {
        let model = StudioModel(provider: ControlledProvider())
        model.toggleLock(2)
        let manager = UndoManager()
        manager.groupsByEvent = false
        model.undoManager = manager
        manager.beginUndoGrouping()
        model.useBrand(.white)
        manager.endUndoGrouping()
        #expect(model.selected == .white)
        #expect(model.locked.isEmpty)
        manager.undo()
        #expect(model.palette == .sample)
        #expect(model.locked == [2])
    }
}

extension StudioModelTests {
    @Test
    func rebrandingPreservesPinnedValuesThroughUndoAndRedo() {
        let model = StudioModel(provider: ControlledProvider())
        let pin = model.system[.brandPrimary, .darkHigh]
        model.setToken(pin, for: .brandPrimary, in: .darkHigh)
        let manager = UndoManager()
        model.undoManager = manager
        manager.groupsByEvent = false
        let before = model.system
        manager.beginUndoGrouping()
        model.useBrand(.white)
        manager.endUndoGrouping()
        #expect(model.system[.brandPrimary, .light] == .color(.white))
        #expect(model.system[.actionPrimary, .darkHigh] == pin)
        manager.undo()
        #expect(model.system == before)
        manager.redo()
        #expect(model.system.isOverridden(.brandPrimary, .darkHigh))
    }

    @Test
    func legacyThemePreservesEveryStandardColor() {
        let model = StudioModel(provider: ControlledProvider())
        let original = InterfaceTheme(palette: .sample)
        model.load(.sample, title: "V2", theme: original)
        #expect(model.theme == original)
        #expect(!model.system.isOverridden(.textPrimary, .darkHigh))
    }
}

extension StudioModelTests {
    @Test func equivalentInputsShareResolutionAndReviewPreservesPins() async throws {
        let provider = ControlledProvider()
        var stream = provider.requests.stream.makeAsyncIterator()
        let model = StudioModel(provider: provider)
        model.toggleLock(4)
        model.setToken(.color(.white), for: .brandSecondary, in: .dark)
        model.prompt = "Coastal #277D87"
        let seed = try #require(RGB(hex: "277D87"))
        let original = model.system
        var pending: DirectionProposal?
        let task = try #require(model.submit { pending = $0 })
        let continuation = try #require(await stream.next())
        continuation.resume(
            returning: PaletteIntent(base: intent.base, harmony: .analogous, direction: .expressive))
        await task.value
        let proposal = try #require(pending)
        #expect(model.system == original)
        #expect(proposal.seed == seed && proposal.recommended == .expressive)
        let image = DirectionProposal(seed: seed, source: .sample, harmony: .analogous)
        let brand = DirectionProposal(seed: seed, harmony: .analogous)
        for style in CreativeDirection.allCases {
            let result = proposal.resolve(style, over: original, locked: model.locked, keepPins: true)
            #expect(result == image.resolve(style, over: original, locked: model.locked, keepPins: true))
            #expect(result == brand.resolve(style, over: original, locked: model.locked, keepPins: true))
            #expect(result[.actionSecondary, .dark] == .color(.white))
        }
        let undo = UndoManager()
        undo.groupsByEvent = false
        model.undoManager = undo
        undo.beginUndoGrouping()
        model.accept(proposal, direction: .expressive, keepLocks: true, keepPins: true)
        undo.endUndoGrouping()
        #expect(model.system.foundations[.primary] == seed)
        #expect(model.palette.colors[4] == Palette.sample.colors[4])
        #expect(model.snapshot.project?.options.direction == .expressive)
        undo.undo()
        #expect(model.system == original)
        #expect(model.options.direction == nil)
    }

    @Test func lateResultCannotPresentAReviewAfterCancellation() async throws {
        let provider = ControlledProvider()
        var stream = provider.requests.stream.makeAsyncIterator()
        let model = StudioModel(provider: provider)
        model.prompt = "Water"
        var presented = false
        let task = try #require(model.submit { _ in presented = true })
        let request = try #require(await stream.next())
        model.cancel()
        request.resume(returning: intent)
        await task.value
        #expect(!presented && model.palette == .sample)
    }
}

extension StudioModelTests {
    @Test func directionPreviewsMatchApplicationWithAndWithoutProtection() {
        let proposal = DirectionProposal(seed: .white, source: BrandFoundations(primary: .black).palette)
        for direction in [nil, CreativeDirection.essential, .expressive, .tonal] {
            for keep in [true, false] {
                let model = StudioModel(provider: ControlledProvider())
                model.toggleLock(0)
                model.setToken(.color(.black), for: .actionPrimary, in: .darkHigh)
                let preview = proposal.resolve(
                    direction, over: model.system,
                    locked: keep ? model.locked : [], keepPins: keep)
                let first: RGB = direction == nil ? .black : .white
                #expect(preview.foundations[.primary] == (keep ? model.selected : first))
                #expect(preview.isOverridden(.actionPrimary, .darkHigh) == keep)
                model.accept(proposal, direction: direction, keepLocks: keep, keepPins: keep)
                #expect(model.system == preview)
            }
        }
    }
}

extension StudioModelTests {
    @Test func sourceLabelsFollowFamilyPositionsWhenLocksMove() {
        let model = StudioModel(provider: ControlledProvider())
        let original = model.selected
        model.toggleLock(0)
        model.move(0, by: 1)
        #expect(model.locked == [1])
        #expect(model.system.foundations[.secondary] == original)
        #expect(BrandFamily.sourceOrder.map { model.system.foundations[$0] } == model.palette.colors)
    }
}

extension StudioModelTests {
    @Test func offlineGenerationRespectsSharedConstraints() throws {
        let model = StudioModel(provider: ControlledProvider(.unavailable(.disabled)))
        model.selection = 1
        let base = model.selected
        model.useSelectedBase = true
        model.harmony = .triadic
        var review: DirectionProposal?
        model.generate { review = $0 }
        let proposal = try #require(review)
        #expect(proposal.seed == base && proposal.harmony == .triadic)
        #expect(proposal.source == Palette(intent: PaletteIntent(base: HSL(base), harmony: .triadic)))
        #expect(model.palette == .sample && !model.isGenerating)
    }
}

extension StudioModelTests {
    @Test func firstLaunchOnlyReturnsOnRequest() {
        #expect(WelcomeMode(completed: false, revisiting: false) == .firstLaunch)
        #expect(WelcomeMode(completed: true, revisiting: false) == nil)
        #expect(WelcomeMode(completed: true, revisiting: true) == .replay)
    }

    @Test func incompleteHexKeepsTheLastPreviewButCannotBeApplied() throws {
        var draft = FirstPalette()
        draft.hex = " #993366 "
        let expected = try #require(RGB(hex: "993366"))
        #expect(draft.seed == expected)
        let last = draft.system
        for edit in ["", "#99", "ZZ3366", "#993366FF"] {
            draft.hex = edit
            #expect(draft.system == last)
            #expect(draft.proposal == nil)
        }
        draft.hex = "008375"
        let proposal = try #require(draft.proposal)
        #expect(proposal.seed.hex == "#008375")
        #expect(draft.system != last)
    }

    @Test(arguments: FirstPalette.starters + [.black, .white])
    func firstPaletteMatchesTheStudioAndCanBeUndone(seed: RGB) throws {
        let model = StudioModel(provider: ControlledProvider(.unavailable(.disabled)))
        let original = model.system
        let draft = FirstPalette(seed: seed)
        let proposal = try #require(draft.proposal)
        let manager = UndoManager()
        model.undoManager = manager
        manager.groupsByEvent = false
        manager.beginUndoGrouping()
        let route = WelcomeMode.firstLaunch.finish(
            proposal, in: model, increasedContrast: true)
        manager.endUndoGrouping()
        #expect(route == nil)
        #expect(model.system == draft.system)
        #expect(model.selected == seed)
        #expect(model.comparing && model.increasedContrast)
        #expect(!model.isGenerating)
        for mode in Appearance.allCases {
            let ink = model.system.preview(.actionOnPrimary, mode)
            let background = model.system.preview(.actionPrimary, mode)
            #expect(TextContrast(ink, on: background).normalAA)
        }
        manager.undo()
        #expect(model.system == original)
    }

    @Test func skipAndReplayLeaveExistingWorkIntact() {
        let model = StudioModel(provider: ControlledProvider())
        model.toggleLock(0)
        model.setToken(.color(.black), for: .actionPrimary, in: .dark)
        let original = model.system
        let title = model.title
        for mode in [WelcomeMode.firstLaunch, .replay] {
            #expect(mode.finish(nil, in: model, increasedContrast: true) == nil)
        }
        let draft = FirstPalette()
        let next = WelcomeMode.replay.finish(draft.proposal, in: model, increasedContrast: true)
        guard case .welcomeReview(let proposal) = next else {
            Issue.record("Revisiting should require direction review")
            return
        }
        #expect(proposal.seed == draft.seed)
        #expect(model.system == original && model.title == title)
        #expect(model.locked == [0])
        #expect(!model.comparing && !model.increasedContrast)
    }
}
