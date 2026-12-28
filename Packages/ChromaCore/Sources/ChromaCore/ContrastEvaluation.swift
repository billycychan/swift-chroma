/// Platform snapshots are transient. Missing entries use the representative preview.
public typealias ContrastSamples = [Appearance: [Token: ContrastPaint]]

/// Encoded sRGB. Keep fractional channels through source-over composition and WCAG evaluation.
public struct ContrastPaint: Hashable, Sendable {
    let red, green, blue: Double
    public let alpha: Double

    public init?(red: Double, green: Double, blue: Double, alpha: Double) {
        guard [red, green, blue, alpha].allSatisfy({ (0...1).contains($0) }) else { return nil }
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    init(_ rgb: RGB) {
        red = Double(rgb.red) / 255
        green = Double(rgb.green) / 255
        blue = Double(rgb.blue) / 255
        alpha = 1
    }

    public var rgb: RGB {
        RGB(
            red: UInt8((red * 255).rounded()), green: UInt8((green * 255).rounded()),
            blue: UInt8((blue * 255).rounded()))
    }

    private init(_ paint: Self, over surface: Self) {
        red = paint.red * paint.alpha + surface.red * (1 - paint.alpha)
        green = paint.green * paint.alpha + surface.green * (1 - paint.alpha)
        blue = paint.blue * paint.alpha + surface.blue * (1 - paint.alpha)
        alpha = 1
    }

    func over(_ backing: Self?) -> Self? {
        if alpha == 1 { return self }
        guard let backing, backing.alpha == 1 else { return nil }
        return Self(self, over: backing)
    }

    var linear: LinearSRGB { LinearSRGB(sRGBRed: red, green: green, blue: blue) }
}

public enum ContrastConfidence: Hashable, Sendable {
    case exact, platformEstimate, previewEstimate, unavailable
}

public enum ContrastVerdict: Sendable {
    case meetsTarget, belowTarget
}

public struct ContrastCheck: Hashable, Sendable {
    public let foreground: Token
    public let background: Token
    public let appearance: Appearance
    public let minimum: Double
    public let confidence: ContrastConfidence
    public let ratio: Double?
    public let ink: ContrastPaint
    public let surface: ContrastPaint
    public let backing: Token?
    public let preferredAdjustment: Token?
    public let isPlatformDefault: Bool
    public let hasOverride: Bool

    public var verdict: ContrastVerdict? { ratio.map { $0 >= minimum ? .meetsTarget : .belowTarget } }
    public var passes: Bool? { verdict.map { $0 == .meetsTarget } }
    public var displayedInk: RGB { ink.over(surface)?.rgb ?? ink.rgb }
}

extension DesignSystem {
    public func reevaluate(_ check: ContrastCheck, using samples: ContrastSamples) -> ContrastCheck {
        evaluate(
            check.foreground, on: check.background, in: check.appearance, minimum: check.minimum,
            using: samples)
    }

    func evaluate(
        _ foreground: Token, on background: Token, in mode: Appearance, minimum: Double,
        using samples: ContrastSamples
    ) -> ContrastCheck {
        var confidence = ContrastConfidence.exact
        var editable: [Token] = []
        func resolve(_ token: Token) -> ContrastPaint {
            switch self[token, mode] {
            case .color(let rgb):
                editable.append(token)
                return ContrastPaint(rgb)
            case .system:
                if let paint = samples[mode]?[token] {
                    if confidence == .exact { confidence = .platformEstimate }
                    return paint
                }
                confidence = .previewEstimate
                return ContrastPaint(preview(token, mode))
            }
        }

        let ink = resolve(foreground)
        let fill = resolve(background)
        // Summit's search field is drawn directly over the trails page.
        let backing: Token? = fill.alpha < 1 && background == .fillTertiary ? .backgroundPrimary : nil
        let surface = fill.over(backing.map(resolve)) ?? fill
        let ratio = ink.over(surface).flatMap { color in
            surface.alpha == 1 ? color.linear.contrastRatio(with: surface.linear) : nil
        }
        let pinned =
            [foreground, background].contains { isOverridden($0, mode) }
            || backing.map { isOverridden($0, mode) } == true
        let preferred = editable.first { isOverridden($0, mode) } ?? editable.first
        return ContrastCheck(
            foreground: foreground, background: background, appearance: mode, minimum: minimum,
            confidence: ratio == nil ? .unavailable : confidence, ratio: ratio, ink: ink, surface: surface,
            backing: backing, preferredAdjustment: preferred, isPlatformDefault: editable.isEmpty && !pinned,
            hasOverride: pinned)
    }
}

public struct ContrastCoverage: Sendable {
    public let total, measured, platform, preview, unavailable, belowTarget: Int
    public var estimated: Int { platform + preview }

    public init(_ checks: [ContrastCheck]) {
        total = checks.count
        measured = checks.count { $0.confidence == .exact }
        platform = checks.count { $0.confidence == .platformEstimate }
        preview = checks.count { $0.confidence == .previewEstimate }
        unavailable = checks.count { $0.confidence == .unavailable }
        belowTarget = checks.count { $0.verdict == .belowTarget }
    }
}

public struct ContrastIssue: Identifiable, Sendable {
    public let id: Token
    public let checks: [ContrastCheck]

    public static func grouped(_ checks: [ContrastCheck]) -> [Self] {
        let failures = checks.filter { !$0.isPlatformDefault && $0.verdict == .belowTarget }
        let grouped = Dictionary(grouping: failures) { $0.preferredAdjustment ?? $0.foreground }
        return grouped.map { token, rows in
            Self(
                id: token,
                checks: rows.sorted { left, right in
                    if left.hasOverride != right.hasOverride { return left.hasOverride }
                    if (left.confidence == .exact) != (right.confidence == .exact) {
                        return left.confidence == .exact
                    }
                    return (left.ratio ?? 0) / left.minimum < (right.ratio ?? 0) / right.minimum
                })
        }.sorted { left, right in
            let a = left.checks.first?.hasOverride == true
            let b = right.checks.first?.hasOverride == true
            if a != b { return a }
            if left.checks.count != right.checks.count { return left.checks.count > right.checks.count }
            return left.id.rawValue < right.id.rawValue
        }
    }
}
