import ChromaCore
import Testing

@Test
func thresholdUsesUnroundedRatio() throws {
    let below = TextContrast(try #require(RGB(hex: "777777")), on: .white)
    let above = TextContrast(try #require(RGB(hex: "767676")), on: .white)
    #expect(!below.normalAA && below.largeAA && !below.largeAAA)
    #expect(above.normalAA && above.largeAAA && !above.normalAAA)
    #expect(TextContrast(.black, on: .white).normalAAA)
    #expect(!TextContrast(.black, on: .black).largeAA)
    for byte in UInt8.min...UInt8.max {
        let gray = RGB(red: byte, green: byte, blue: byte)
        #expect(TextContrast(gray.contrastingInk, on: gray).normalAA)
    }
}

@Test
func coverageSeparatesMeasuredPairsFromEstimates() {
    var system = DesignSystem(palette: .sample)
    let initial = ContrastCoverage(system.contrastChecks)
    #expect(initial.total == 152 && initial.measured == 8)
    #expect(initial.belowTarget == 0 && initial.preview == 144 && initial.unavailable == 0)

    func selectionCoverage() -> ContrastCoverage {
        ContrastCoverage(system.contrastChecks.filter { $0.foreground == .selectionForeground })
    }
    system.set(.color(.white), for: .selectionForeground, in: .dark)
    #expect(selectionCoverage().measured == 0)
    system.set(.color(.white), for: .selectionBackground, in: .dark)
    let selection = selectionCoverage()
    #expect(selection.total == 4 && selection.measured == 1 && selection.estimated == 3)
    #expect(selection.belowTarget == 1)
    system.set(.color(.black), for: .selectionBackground, in: .dark)
    #expect(selectionCoverage().belowTarget == 0)
    system.set(nil, for: .selectionBackground, in: .dark)
    #expect(selectionCoverage().estimated == 4)
}

@Test func whiteTintProducesOneIssueAndOneReviewedPin() throws {
    var system = DesignSystem(palette: .sample)
    system.set(.color(.white), for: .actionTint, in: .light)
    let groups = ContrastIssue.grouped(system.contrastChecks)
    #expect(groups.map(\.id) == [.actionTint])
    let group = try #require(groups.first)
    #expect(group.checks.count == 5)
    #expect(group.checks.first?.ratio == 1)
    #expect(group.checks.allSatisfy { $0.confidence == .previewEstimate })
    let repaired = system.repairingContrast(only: group.id)
    #expect(ContrastIssue.grouped(repaired.contrastChecks).isEmpty)
    var expected = system
    expected.set(repaired[.actionTint, .light], for: .actionTint, in: .light)
    #expect(repaired == expected)
}

@Test func platformAlphaIsComposedBeforeLinearizationWithoutByteRounding() throws {
    let system = DesignSystem(palette: .sample)
    let half = try #require(ContrastPaint(red: 0, green: 0, blue: 0, alpha: 0.5))
    let white = try #require(ContrastPaint(red: 1, green: 1, blue: 1, alpha: 1))
    let samples: ContrastSamples = [
        .light: [.textPrimary: half, .backgroundPrimary: white, .fillTertiary: half, .surfaceCard: half]
    ]
    let checks = system.contrastChecks(using: samples)
    func check(_ surface: Token) throws -> ContrastCheck {
        try #require(
            checks.first {
                $0.appearance == .light && $0.foreground == .textPrimary && $0.background == surface
            })
    }
    let label = try check(.backgroundPrimary)
    #expect(label.confidence == .platformEstimate && label.verdict == .belowTarget)
    let ratio = try #require(label.ratio)
    #expect(abs(ratio - 3.976653024912438) < 1e-12)
    let search = try check(.fillTertiary)
    #expect(search.backing == .backgroundPrimary && search.confidence == .platformEstimate)
    #expect(search.displayedInk.red == 64 && search.surface.rgb.red == 128)
    let unknown = try check(.surfaceCard)
    #expect(unknown.confidence == .unavailable && unknown.ratio == nil && unknown.verdict == nil)
    #expect(try check(.surfaceSecondary).confidence == .previewEstimate)
    #expect(ContrastIssue.grouped(checks).isEmpty)
    #expect(system.repairingContrast(using: samples) == system)
    #expect(ContrastPaint(red: .nan, green: 0, blue: 0, alpha: 0.5) == nil)
}

@Test func platformEstimatesDriveRepairsWithoutReplacingDynamicReferences() throws {
    var system = DesignSystem(palette: .sample)
    var samples: ContrastSamples = [:]
    for mode in Appearance.allCases {
        let channel: Double = mode.isDark ? 0 : 1
        samples[mode] = [
            .backgroundPrimary: try #require(
                ContrastPaint(red: channel, green: channel, blue: channel, alpha: 1))
        ]
        system.set(.system, for: .backgroundPrimary, in: mode)
        system.set(.color(mode.isDark ? .black : .white), for: .actionTint, in: mode)
    }
    let checks = system.contrastChecks(using: samples)
    let failures = checks.filter { $0.foreground == .actionTint && $0.background == .backgroundPrimary }
    #expect(failures.map(\.appearance) == Appearance.allCases)
    #expect(failures.allSatisfy { $0.confidence == .platformEstimate && $0.ratio == 1 })
    #expect(ContrastIssue.grouped(checks).count == 1)
    let fixed = system.repairingContrast(using: samples)
    for check in failures {
        #expect(fixed.reevaluate(check, using: samples).verdict == .meetsTarget)
        #expect(fixed[.backgroundPrimary, check.appearance] == .system)
        #expect(fixed.isOverridden(.backgroundPrimary, check.appearance))
    }
}

@Test func automaticBrandFailureKeepsDownstreamLabelsAutomatic() {
    var system = DesignSystem(palette: .sample)
    system.set(.color(.white), for: .brandSecondary, in: .light)
    let repaired = system.repairingContrast()
    #expect(repaired != system)
    #expect(!repaired.isOverridden(.actionSecondary, .light))
    #expect(!repaired.isOverridden(.actionOnSecondary, .light))
    #expect(repaired[.actionSecondary, .light] == repaired[.brandSecondary, .light])
    #expect(ContrastIssue.grouped(repaired.contrastChecks).isEmpty)
}

@Test func selectionRepairsOnlyThisAppearanceAndPrioritizesPinsOverGeneratedColors() throws {
    let palette = try #require(Palette(colors: [.black, .white, .black, .white, .black]))
    var system = DesignSystem(palette: palette)
    system.set(.color(.white), for: .actionTint, in: .light)
    system.set(.color(.white), for: .actionTint, in: .lightHigh)
    let issues = ContrastIssue.grouped(system.contrastChecks)
    #expect(issues.map(\.id) == [.actionTint, .brandSecondary])
    #expect(issues.last?.checks.first?.hasOverride == false)
    let fixed = system.repairingContrast(only: .actionTint, in: .light)
    #expect(fixed[.actionTint, .light] != .color(.white))
    #expect(fixed[.actionTint, .lightHigh] == .color(.white))
    #expect(!fixed.isOverridden(.brandSecondary, .light))
}

@Test func aTranslucentForegroundRecomposesWhenTheExplicitBackgroundChanges() throws {
    var system = DesignSystem(palette: .sample)
    system.set(.color(.black), for: .surfaceCard, in: .light)
    let paint = try #require(ContrastPaint(red: 0, green: 0, blue: 0, alpha: 0.85))
    let samples: ContrastSamples = [.light: [.textSecondary: paint]]
    let row = try #require(
        system.contrastChecks(using: samples).first {
            $0.foreground == .textSecondary && $0.background == .surfaceCard && $0.appearance == .light
        })
    #expect(row.ratio == 1 && row.preferredAdjustment == .surfaceCard)
    let repaired = try #require(system.repairing(row, adjusting: .surfaceCard, using: samples))
    let result = repaired.reevaluate(row, using: samples)
    #expect(result.displayedInk != row.displayedInk)
    #expect(result.passes == true && result.confidence == .platformEstimate)
    #expect(repaired[.textSecondary, .light] == .system)
}
