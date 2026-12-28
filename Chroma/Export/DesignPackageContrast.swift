import ChromaCore
import Foundation

extension ContrastConfidence {
    var title: String {
        switch self {
        case .exact: "Exact"
        case .platformEstimate: "Mac estimate"
        case .previewEstimate: "Preview estimate"
        case .unavailable: "Unavailable"
        }
    }
}

extension ContrastCheck {
    var ratioText: String {
        guard let ratio else { return "—" }
        let prefix = ratio < minimum && (ratio * 100).rounded() >= minimum * 100 ? "<" : ""
        return prefix + String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), ratio) + "∶1"
    }

    var resultText: String {
        switch verdict {
        case .belowTarget: "Below target"
        case .meetsTarget: "Meets target"
        case nil: "Unknown backing"
        }
    }
}
