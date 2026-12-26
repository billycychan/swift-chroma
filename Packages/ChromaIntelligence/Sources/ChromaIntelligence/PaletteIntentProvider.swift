import ChromaCore

public protocol PaletteIntentProvider: Sendable {
    var availability: IntelligenceAvailability { get }
    func generateIntent(for prompt: String) async throws -> PaletteIntent
}

public enum IntelligenceAvailability: Equatable, Sendable {
    case available
    case unavailable(Reason)

    public enum Reason: Sendable {
        case unsupportedDevice, disabled, preparing, unsupportedLanguage, unknown
    }
}

public enum IntentError: Error, Equatable {
    case unavailable(IntelligenceAvailability.Reason)
    case invalidResponse
    case refused
    case promptTooLong
    case generationFailed
}
