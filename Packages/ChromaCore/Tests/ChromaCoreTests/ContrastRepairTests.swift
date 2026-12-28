import ChromaCore
import Testing

private func labelCheck(_ system: DesignSystem) throws -> ContrastCheck {
    try #require(system.contrastChecks.first { $0.foreground == .actionOnPrimary && $0.appearance == .light })
}

@Test func dynamicReferencesUsePreviewEstimatesByDefault() {
    let system = DesignSystem(palette: .sample)
    let checks = system.contrastChecks
    #expect(Set(checks).count == checks.count)
    for mode in Appearance.allCases {
        #expect(
            checks.contains {
                $0.foreground == .textPrimary && $0.appearance == mode && $0.confidence == .previewEstimate
            })
        #expect(
            checks.contains {
                $0.foreground == .actionOnPrimary && $0.appearance == mode && $0.passes == true
            })
        #expect(checks.contains { $0.minimum == 3 && $0.appearance == mode })
    }
    #expect(system.repairingContrast() == system)
}

@Test func repairsUseEncodedBytesAndPreserveOtherAppearances() throws {
    var system = DesignSystem(palette: .sample)
    system.set(.color(.white), for: .actionPrimary, in: .light)
    system.set(.color(try #require(RGB(hex: "777777"))), for: .actionOnPrimary, in: .light)
    let failure = try labelCheck(system)
    #expect(failure.passes == false)
    let label = try #require(system.repairing(failure, adjusting: .actionOnPrimary))
    #expect(try labelCheck(label).passes == true)
    #expect(label[.actionPrimary, .light] == .color(.white))
    #expect(label[.actionOnPrimary, .darkHigh] == system[.actionOnPrimary, .darkHigh])
    #expect(label.repairing(failure, adjusting: .actionOnPrimary) == nil)
    let fill = try #require(system.repairing(failure, adjusting: .actionPrimary))
    #expect(try labelCheck(fill).passes == true)
    #expect(fill[.actionOnPrimary, .light] == system[.actionOnPrimary, .light])
    #expect(system.repairing(failure, adjusting: .textPrimary) == nil)
}

@Test func batchRepairNeverTradesOneFailureForAnother() {
    var system = DesignSystem(palette: .sample)
    for mode in Appearance.allCases {
        system.set(.color(.black), for: .textPrimary, in: mode)
        system.set(.color(.white), for: .surfaceCard, in: mode)
        system.set(.color(.black), for: .backgroundPrimary, in: mode)
        system.set(.color(.black), for: .actionPrimary, in: mode)
        system.set(.color(.black), for: .actionOnPrimary, in: mode)
    }
    let draft = system.repairingContrast()
    #expect(
        draft.contrastChecks.count { $0.passes == false } < system.contrastChecks.count { $0.passes == false }
    )
    for (before, after) in zip(system.contrastChecks, draft.contrastChecks) {
        if before.passes == true { #expect(after.passes == true) }
        if before.passes == nil { #expect(after.passes == nil) }
    }
    #expect(draft.repairingContrast() == draft)
}
