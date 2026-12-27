/// One usage relationship evaluated at full precision. Dynamic references require runtime inspection.
public struct ContrastCheck: Hashable, Sendable {
    public let foreground: Token
    public let background: Token
    public let appearance: Appearance
    public let ratio: Double?
    public let minimum: Double
    public var passes: Bool? { ratio.map { $0 >= minimum } }
}

/// Counts check rows, including a separate row for each appearance.
public struct ContrastCoverage: Sendable {
    public let total: Int
    public let measured: Int
    public let failed: Int
    public var passed: Int { measured - failed }
    public var needsVerification: Int { total - measured }

    public init(_ checks: [ContrastCheck]) {
        total = checks.count
        measured = checks.count { $0.ratio != nil }
        failed = checks.count { $0.passes == false }
    }
}

extension DesignSystem {
    public var contrastChecks: [ContrastCheck] {
        let relationships: [(Token, Token, Double)] = [
            (.actionOnPrimary, .actionPrimary, 4.5), (.actionOnSecondary, .actionSecondary, 4.5),
            (.selectionForeground, .selectionBackground, 4.5),
            (.textPrimary, .backgroundPrimary, 4.5), (.textPrimary, .surfaceCard, 4.5),
            (.textSecondary, .backgroundPrimary, 4.5), (.textSecondary, .surfaceCard, 4.5),
            (.textPrimary, .backgroundGroupedSecondary, 4.5),
            (.textPlaceholder, .fillTertiary, 4.5), (.textPlaceholder, .backgroundGroupedSecondary, 4.5),
            (.textSecondary, .surfaceSecondary, 4.5), (.actionTint, .surfaceElevated, 3),
            (.actionTint, .backgroundPrimary, 4.5), (.actionTint, .surfaceCard, 4.5),
            (.actionDestructive, .surfaceCard, 4.5), (.statusSuccess, .backgroundPrimary, 4.5),
            (.statusWarning, .surfaceCard, 4.5), (.statusError, .surfaceCard, 4.5),
            (.statusInformation, .surfaceCard, 4.5),
            (.textSecondary, .backgroundGroupedSecondary, 4.5),
            (.textSecondary, .backgroundGrouped, 4.5), (.textPrimary, .backgroundGrouped, 4.5),
            (.textPrimary, .fillTertiary, 4.5), (.textPrimary, .surfaceSecondary, 4.5),
            (.textPrimary, .surfaceElevated, 4.5), (.textPrimary, .backgroundSecondary, 4.5),
            (.actionTint, .backgroundGrouped, 4.5), (.actionTint, .backgroundGroupedSecondary, 4.5),
            (.actionDestructive, .backgroundGroupedSecondary, 4.5),
            (.actionDestructive, .backgroundPrimary, 3), (.brandSecondary, .backgroundGroupedSecondary, 3),
            (.statusWarning, .backgroundPrimary, 4.5), (.statusError, .backgroundPrimary, 4.5),
            (.statusInformation, .backgroundPrimary, 4.5),
            (.statusSuccess, .backgroundGroupedSecondary, 3),
            (.statusInformation, .backgroundGroupedSecondary, 3),
            (.borderFocus, .backgroundPrimary, 3), (.borderStrong, .surfaceCard, 3),
        ]
        return Appearance.allCases.flatMap { appearance in
            relationships.map { foreground, background, minimum in
                let ratio: Double?
                if case .color(let text) = self[foreground, appearance],
                    case .color(let surface) = self[background, appearance]
                {
                    ratio = text.contrastRatio(with: surface)
                } else {
                    ratio = nil
                }
                return ContrastCheck(
                    foreground: foreground, background: background, appearance: appearance, ratio: ratio,
                    minimum: minimum)
            }
        }
    }
}

extension DesignSystem {
    /// Search toward both ends of the OKLCH lightness axis. Test the actual encoded bytes,
    /// preserving hue and reducing chroma only at a gamut boundary.
    public func repairing(_ failure: ContrastCheck, adjusting token: Token) -> Self? {
        let mode = failure.appearance
        guard failure.passes == false, token == failure.foreground || token == failure.background,
            case .color(let original) = self[token, mode],
            case .color(let fixed) = self[
                token == failure.foreground ? failure.background : failure.foreground, mode]
        else { return nil }
        let current = contrastChecks
        guard let index = current.firstIndex(of: failure) else { return nil }
        let constraints: [(RGB, Double)] = current.compactMap { check in
            guard check.appearance == mode, let ratio = check.ratio,
                check.foreground == token || check.background == token
            else { return nil }
            let other = check.foreground == token ? check.background : check.foreground
            if (other == .actionOnPrimary || other == .actionOnSecondary) && !isOverridden(other, mode) {
                return nil
            }
            guard case .color(let color) = self[other, mode] else { return nil }
            return (color, min(ratio, check.minimum))
        }
        let base = OKLCH(original)
        var seen: Set<RGB> = [original]
        // Step in both directions at the same perceptual distance. Include the
        // endpoints even when the starting lightness is off the sampling grid.
        for step in 1...512 {
            let delta = Double(step) / 512
            for target in [max(0, base.lightness - delta), min(1, base.lightness + delta)] {
                let proposed = base.mappedToSRGB(at: target).linearRGB.encoded
                guard seen.insert(proposed).inserted,
                    proposed.contrastRatio(with: fixed) >= failure.minimum,
                    constraints.allSatisfy({ proposed.contrastRatio(with: $0.0) >= $0.1 })
                else { continue }
                var copy = self
                copy.set(.color(proposed), for: token, in: mode)
                // Resolving again includes automatic dependents such as button labels.
                let updated = copy.contrastChecks
                let compatible = zip(current, updated).allSatisfy { before, after in
                    guard let previous = before.ratio else { return true }
                    guard let next = after.ratio else { return false }
                    return next >= min(previous, before.minimum)
                }
                if compatible && updated[index].passes == true { return copy }
            }
        }
        return nil
    }

    /// Every accepted change removes at least one failure. Some sets of
    /// constraints have no single-token solution and are left for manual review.
    public func repairingContrast() -> Self {
        var draft = self
        while true {
            let failures = draft.contrastChecks.filter { $0.passes == false }
            var next: Self?
            for failure in failures {
                next =
                    draft.repairing(failure, adjusting: failure.foreground)
                    ?? draft.repairing(failure, adjusting: failure.background)
                if next != nil { break }
            }
            guard let next else { return draft }
            draft = next
        }
    }
}
