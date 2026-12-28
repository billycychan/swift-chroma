extension DesignSystem {
    /// Search both directions in OKLCH, testing final encoded colors and their automatic dependents.
    public func repairing(
        _ failure: ContrastCheck, adjusting token: Token, using samples: ContrastSamples = [:]
    ) -> Self? {
        let mode = failure.appearance
        guard failure.verdict == .belowTarget,
            token == failure.foreground || token == failure.background || token == failure.backing,
            case .color(let original) = self[token, mode],
            reevaluate(failure, using: samples) == failure
        else { return nil }
        let current = checks(in: mode, using: samples)
        let base = OKLCH(original)
        var seen: Set<RGB> = [original]
        for step in 1...512 {
            if Task.isCancelled { return nil }
            let delta = Double(step) / 512
            for target in [max(0, base.lightness - delta), min(1, base.lightness + delta)] {
                let proposed = base.mappedToSRGB(at: target).linearRGB.encoded
                guard seen.insert(proposed).inserted else { continue }
                var copy = self
                copy.set(.color(proposed), for: token, in: mode)
                guard copy.reevaluate(failure, using: samples).passes == true else { continue }
                let compatible = current.allSatisfy { before in
                    guard let previous = before.ratio else { return true }
                    guard let next = copy.reevaluate(before, using: samples).ratio else { return false }
                    return next >= min(previous, before.minimum)
                }
                if compatible { return copy }
            }
        }
        return nil
    }

    /// Each step removes at least one failure. Never replace a native reference.
    public func repairingContrast(
        using samples: ContrastSamples = [:], only role: Token? = nil, in mode: Appearance? = nil
    ) -> Self {
        var draft = self
        while !Task.isCancelled {
            let groups = ContrastIssue.grouped(draft.contrastChecks(using: samples))
            var next: Self?
            for group in groups where role == nil || group.id == role {
                for row in group.checks where mode == nil || mode == row.appearance {
                    let candidates = role.map { [$0] } ?? [group.id, row.foreground, row.background]
                    for token in candidates {
                        next = draft.repairing(row, adjusting: token, using: samples)
                        if next != nil { break }
                    }
                    if next != nil { break }
                }
                if next != nil { break }
            }
            guard let next else { break }
            draft = next
        }
        return draft
    }
}
