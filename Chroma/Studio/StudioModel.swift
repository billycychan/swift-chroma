import ChromaCore
import ChromaIntelligence
import Foundation
import Observation

@MainActor @Observable
final class StudioModel {
    private(set) var system = DesignSystem(palette: .sample)
    var palette: Palette { system.foundations.palette }
    var theme: InterfaceTheme { system.sampleTheme }
    var darkPreview: Bool
    var increasedContrast = false
    var comparing = false
    var focusedCanvas = false
    var canvas = StudioCanvas.summit {
        didSet {
            if canvas != oldValue {
                focusedSource = false
                hoveredToken = nil
                gallery.hovered = nil
                gallery.focused = nil
            }
        }
    }
    var gallery = GalleryInspection()
    var screen = SummitScreen.detail {
        didSet { if screen != oldValue { example = nil } }
    }
    var desktop = false {
        didSet { if desktop != oldValue { example = nil } }
    }
    var highlighting = true
    var interacting = false {
        didSet {
            if interacting { stopHighlighting() }
        }
    }
    var summit = SummitSession()
    var example: (screen: SummitScreen, desktop: Bool, token: Token)?
    var hoveredToken: Token?
    var inspectedToken: Token = .actionPrimary
    var tokenRevealRequest = 0
    var appearance: Appearance {
        get {
            darkPreview ? (increasedContrast ? .darkHigh : .dark) : (increasedContrast ? .lightHigh : .light)
        }
        set {
            darkPreview = newValue.isDark
            increasedContrast = newValue.isHigh
        }
    }

    func inspect(_ token: Token, in appearance: Appearance, revealInBrowser: Bool = true) {
        interacting = false
        let inView = visibleTokens.contains(token)
        focusedSource = false
        inspectedToken = token
        self.appearance = appearance
        focusedCanvas = false
        highlighting = inView || example != nil || token == .brandPrimary || token == .brandSecondary
        if revealInBrowser { tokenRevealRequest += 1 }
    }
    var focusedSource = false
    var exportFocus: SwiftColor {
        focusedSource ? .swatch(BrandFamily.sourceOrder[selection]) : .role(canvasToken)
    }

    func selectSource(_ index: Int) {
        selection = index
        focusedSource = true
    }

    var selection = 0
    private(set) var title = "Coastal Drift"
    private(set) var locked: Set<Int> = []
    @ObservationIgnored weak var undoManager: UndoManager?
    var allLocked: Bool { locked.count == palette.colors.count }
    var selected: RGB { palette.colors[selection] }
    var prompt = ""
    static let promptExamples = [
        "Soft lavender mist over a pine forest",
        "Bold citrus packaging with a cool blue accent",
        "A quiet, monochrome ink drawing",
        "Sunlit sandstone and deep terracotta at dusk",
    ]

    var hasCustomPrompt: Bool {
        !prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !Self.promptExamples.contains(prompt)
    }

    func usePromptExample(_ example: String, replacingDraft: Bool = false) {
        guard availability == .available, !isGenerating, replacingDraft || !hasCustomPrompt else { return }
        prompt = example
        failure = nil
    }

    var options = ProjectOptions()
    let packages: PackageBookmarks
    var exportDirectory: URL?
    var sessionFile: SwiftFileLocation?
    var swiftFile: SwiftFileLocation? {
        sessionFile ?? packages.files.first { $0.bookmark?.id == options.swiftFileID }
    }

    func forgetFile(_ file: SwiftFileLocation) {
        if swiftFile?.url == file.url {
            sessionFile = nil
            options.swiftFileID = nil
        }
        if let id = file.bookmark?.id { packages.forget(id) }
    }

    var harmony: Harmony? {
        get { options.harmony }
        set { options.harmony = newValue }
    }
    var useSelectedBase: Bool {
        get { options.useSelectedBase }
        set { options.useSelectedBase = newValue }
    }
    var snapshot: SavedPalette {
        SavedPalette(name: title, system: system, options: options, selection: selection, locked: locked)
    }
    var promptBase: RGB? {
        if useSelectedBase { return selected }
        return prompt.split(whereSeparator: { $0.isWhitespace || ",.;:()".contains($0) })
            .first(where: { $0.hasPrefix("#") && RGB(hex: String($0)) != nil })
            .flatMap { RGB(hex: String($0)) }
    }
    private(set) var availability: IntelligenceAvailability
    private(set) var failure: IntentError?
    private let provider: any PaletteIntentProvider
    private var sequence = ManualPaletteSequence()
    private var requestID: UUID?
    private var task: Task<Void, Never>?

    init(
        provider: any PaletteIntentProvider, darkPreview: Bool = false,
        packages: PackageBookmarks = PackageBookmarks(defaults: nil)
    ) {
        self.packages = packages
        self.darkPreview = darkPreview
        self.provider = provider
        availability = provider.availability
    }

    var isGenerating: Bool { task != nil }
    var canSubmit: Bool {
        !allLocked && availability == .available
            && !prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func refreshAvailability() {
        availability = provider.availability
    }

    func useBrand(_ seed: RGB) {
        cancel()
        let colors = BrandFoundations(primary: seed).palette
        apply(
            system.rebased(on: colors), selection: 0, locked: [], title: seed.shadeName, action: "Apply Brand"
        )
    }

    func accept(_ proposal: DirectionProposal, direction: CreativeDirection?, keepLocks: Bool, keepPins: Bool)
    {
        cancel()
        let pins = keepLocks ? locked : []
        let draft = proposal.resolve(direction, over: system, locked: pins, keepPins: keepPins)
        var choices = options
        choices.direction = direction
        apply(
            draft, selection: 0, locked: pins, title: proposal.title,
            action: "Apply Color Direction", project: choices, directory: exportDirectory, file: sessionFile)
    }

    func generate(review: ((DirectionProposal) -> Void)? = nil) {
        cancel()
        failure = nil
        guard !allLocked else { return }
        let next = sequence.next(after: palette, base: useSelectedBase ? selected : nil, harmony: harmony)
        if let review {
            review(
                DirectionProposal(
                    seed: next.colors[2], source: next, harmony: harmony, recommended: nil,
                    title: next.suggestedName))
        } else {
            applyGenerated(next)
        }
    }

    private func applyGenerated(_ next: Palette) {
        var colors = next.colors
        for index in locked { colors[index] = palette.colors[index] }
        guard let merged = Palette(colors: colors) else { return }
        apply(
            DesignSystem(palette: merged), selection: 0, locked: locked, title: merged.suggestedName,
            action: "Generate Palette")
    }

    func toggleLock(_ index: Int) {
        guard palette.colors.indices.contains(index) else { return }
        var pins = locked
        pins.formSymmetricDifference([index])
        cancel()
        apply(system, selection: selection, locked: pins, title: title, action: "Change Lock")
    }

    func edit(_ color: RGB) {
        guard selected != color else { return }
        var colors = palette.colors
        colors[selection] = color
        guard let edited = Palette(colors: colors) else { return }
        cancel()
        apply(
            system.rebased(on: edited), selection: selection, locked: locked,
            title: title, action: "Edit Color")
    }

    func move(_ index: Int, by offset: Int) {
        let destination = index + offset
        var colors = palette.colors
        guard colors.indices.contains(index), colors.indices.contains(destination) else { return }
        colors.swapAt(index, destination)
        var pins = locked
        if pins.contains(index) != pins.contains(destination) {
            pins.formSymmetricDifference([index, destination])
        }
        guard let reordered = Palette(colors: colors) else { return }
        cancel()
        apply(
            system.rebased(on: reordered), selection: destination,
            locked: pins, title: title, action: "Move Color")
    }

    func rename(_ name: String) { title = name }

    func inspectThemeRole(_ role: ThemeRole, dark: Bool) {
        inspectCanvas(role.token, in: dark ? .dark : .light)
    }

    func setColor(_ color: RGB, for role: ThemeRole, dark: Bool) {
        setToken(.color(color), for: role.token, in: dark ? .dark : .light)
    }

    func setToken(_ value: TokenValue?, for token: Token, in mode: Appearance) {
        var edited = system
        edited.set(value, for: token, in: mode)
        updateSystem(edited, action: "Change Interface Color")
    }

    func comparisonDraft(_ edited: InterfaceTheme) -> DesignSystem {
        let original = theme
        var result = system
        for dark in [false, true] {
            let mode: Appearance = dark ? .dark : .light
            for role in ThemeRole.allCases {
                let chosen = edited[role, dark: dark]
                if chosen != original[role, dark: dark] || chosen != result.preview(role.token, mode) {
                    result.set(.color(chosen), for: role.token, in: mode)
                }
            }
        }
        return result
    }

    var canResetTheme: Bool {
        ThemeRole.allCases.contains {
            system.isOverridden($0.token, .light) || system.isOverridden($0.token, .dark)
        }
    }

    func resetTheme() {
        var edited = system
        for role in ThemeRole.allCases {
            edited.set(nil, for: role.token, in: .light)
            edited.set(nil, for: role.token, in: .dark)
        }
        updateSystem(edited, action: "Reset Interface Colors")
    }

    func updateSystem(_ edited: DesignSystem, action: String) {
        guard edited != system else { return }
        cancel()
        apply(edited, selection: selection, locked: locked, title: title, action: action)
    }

    func load(_ palette: Palette, title: String, theme: InterfaceTheme? = nil) {
        load(DesignSystem(palette: palette, legacy: theme), title: title)
    }

    func load(_ system: DesignSystem, title: String) {
        cancel()
        focusedSource = false
        apply(system, selection: 0, locked: [], title: title, action: "Load Palette")
    }

    func open(_ entry: SavedPalette) {
        guard entry.isValid, let saved = entry.system else { return }
        cancel()
        apply(
            saved, selection: entry.project?.selection ?? 0, locked: Set(entry.project?.locks ?? []),
            title: entry.name, action: "Open Project", project: entry.project?.options ?? ProjectOptions())
    }

    private func apply(
        _ next: DesignSystem, selection index: Int, locked pins: Set<Int>,
        title name: String, action: String, project: ProjectOptions? = nil, directory: URL? = nil,
        file: SwiftFileLocation? = nil
    ) {
        undoManager?.registerUndo(withTarget: self) {
            [system, selection, locked, title, options, exportDirectory, sessionFile] model in
            model.cancel()
            model.apply(
                system, selection: selection, locked: locked, title: title, action: action,
                project: project == nil ? nil : options, directory: exportDirectory, file: sessionFile)
        }
        undoManager?.setActionName(action)
        failure = nil
        if let project {
            focusedSource = false
            options = project
            exportDirectory = directory
            sessionFile = file
        }
        system = next
        selection = index
        locked = pins
        title = name
    }

    func cancel() {
        requestID = nil
        task?.cancel()
        task = nil
    }

    @discardableResult
    func submit(review: ((DirectionProposal) -> Void)? = nil) -> Task<Void, Never>? {
        refreshAvailability()
        guard canSubmit else { return nil }
        cancel()
        failure = nil
        let id = UUID()
        requestID = id
        let text = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        let base = promptBase
        let requestedHarmony = harmony
        task = Task { [weak self, provider] in
            // A superseded provider may still finish. Only the current request owns the UI.
            defer {
                if self?.requestID == id {
                    self?.task = nil
                    self?.requestID = nil
                }
            }
            do {
                try Task.checkCancellation()
                let intent = try await provider.generateIntent(for: text)
                guard let self, self.requestID == id, !Task.isCancelled else { return }
                let resolved = PaletteIntent(
                    base: base.map(HSL.init) ?? intent.base,
                    harmony: requestedHarmony ?? intent.harmony)
                let generated = Palette(intent: resolved)
                if let review {
                    review(
                        DirectionProposal(
                            seed: base ?? intent.base.rgb, source: generated, harmony: resolved.harmony,
                            recommended: intent.direction, title: generated.suggestedName))
                } else {
                    self.applyGenerated(generated)
                }
            } catch {
                guard let self, self.requestID == id, !Task.isCancelled, !(error is CancellationError) else {
                    return
                }
                self.failure = error as? IntentError ?? .generationFailed
                self.refreshAvailability()
            }
        }
        return task
    }
}
