extension DesignSystem {
    public var contrastChecks: [ContrastCheck] { contrastChecks(using: [:]) }

    public func contrastChecks(using samples: ContrastSamples) -> [ContrastCheck] {
        Appearance.allCases.flatMap { checks(in: $0, using: samples) }
    }

    func checks(in appearance: Appearance, using samples: ContrastSamples) -> [ContrastCheck] {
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
        return relationships.map { foreground, background, minimum in
            evaluate(foreground, on: background, in: appearance, minimum: minimum, using: samples)
        }
    }
}
