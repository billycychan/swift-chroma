import ChromaCore
import ChromaIntelligence
import Foundation
import Observation

@MainActor @Observable
final class StudioModel {
    private(set) var palette = Palette.sample
    private(set) var theme = InterfaceTheme(palette: .sample)
    var darkPreview: Bool
    var selection = 0
    private(set) var title = "Coastal Drift"
    private(set) var locked: Set<Int> = []
    @ObservationIgnored weak var undoManager: UndoManager?
    var allLocked: Bool { locked.count == palette.colors.count }
    var selected: RGB { palette.colors[selection] }
    var prompt = ""
    var harmony: Harmony?
    var useSelectedBase = false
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

    init(provider: any PaletteIntentProvider, darkPreview: Bool = false) {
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
        apply(colors, selection: 0, locked: [], title: seed.shadeName, action: "Apply Brand")
    }

    func generate() {
        cancel()
        failure = nil
        guard !allLocked else { return }
        let next = sequence.next(after: palette)
        applyGenerated(next)
    }

    private func applyGenerated(_ next: Palette) {
        var colors = next.colors
        for index in locked { colors[index] = palette.colors[index] }
        guard let merged = Palette(colors: colors) else { return }
        apply(merged, selection: 0, locked: locked, title: merged.suggestedName, action: "Generate Palette")
    }

    func toggleLock(_ index: Int) {
        guard palette.colors.indices.contains(index) else { return }
        var pins = locked
        pins.formSymmetricDifference([index])
        cancel()
        apply(palette, theme: theme, selection: selection, locked: pins, title: title, action: "Change Lock")
    }

    func edit(_ color: RGB) {
        guard selected != color else { return }
        var colors = palette.colors
        colors[selection] = color
        guard let edited = Palette(colors: colors) else { return }
        cancel()
        apply(
            edited, theme: theme.adapted(from: palette, to: edited), selection: selection, locked: locked,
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
            reordered, theme: theme.adapted(from: palette, to: reordered), selection: destination,
            locked: pins, title: title, action: "Move Color")
    }

    func rename(_ name: String) { title = name }

    func setColor(_ color: RGB, for role: ThemeRole, dark: Bool) {
        var edited = theme
        edited[role, dark: dark] = color
        updateTheme(edited, action: "Change Interface Color")
    }

    func applyComparison(_ edited: InterfaceTheme) {
        updateTheme(edited, action: "Apply Contrast Comparison")
    }

    func resetTheme() {
        updateTheme(InterfaceTheme(palette: palette), action: "Reset Interface Colors")
    }

    private func updateTheme(_ edited: InterfaceTheme, action: String) {
        guard edited != theme else { return }
        cancel()
        apply(palette, theme: edited, selection: selection, locked: locked, title: title, action: action)
    }

    func load(_ palette: Palette, title: String, theme: InterfaceTheme? = nil) {
        cancel()
        apply(palette, theme: theme, selection: 0, locked: [], title: title, action: "Load Palette")
    }

    private func apply(
        _ next: Palette, theme nextTheme: InterfaceTheme? = nil, selection index: Int, locked pins: Set<Int>,
        title name: String, action: String
    ) {
        undoManager?.registerUndo(withTarget: self) { [palette, theme, selection, locked, title] model in
            model.cancel()
            model.apply(
                palette, theme: theme, selection: selection, locked: locked, title: title, action: action)
        }
        undoManager?.setActionName(action)
        failure = nil
        palette = next
        theme = nextTheme ?? InterfaceTheme(palette: next)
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
    func submit() -> Task<Void, Never>? {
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
                self.applyGenerated(generated)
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
