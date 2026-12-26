import ChromaCore
import ChromaIntelligence
import Foundation
import Observation

@MainActor @Observable
final class StudioModel {
    private(set) var palette = Palette.sample
    var selection = 0
    var prompt = ""
    private(set) var availability: IntelligenceAvailability
    private(set) var failure: IntentError?
    private let provider: any PaletteIntentProvider
    private var sequence = ManualPaletteSequence()
    private var requestID: UUID?
    private var task: Task<Void, Never>?

    init(provider: any PaletteIntentProvider) {
        self.provider = provider
        availability = provider.availability
    }

    var isGenerating: Bool { task != nil }
    var canSubmit: Bool {
        availability == .available && !prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func refreshAvailability() {
        availability = provider.availability
    }

    func generate() {
        cancel()
        failure = nil
        palette = sequence.next(after: palette)
        selection = 0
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
                self.palette = Palette(intent: intent)
                self.selection = 0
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
