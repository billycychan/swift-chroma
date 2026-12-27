import ChromaCore
import Foundation

extension DesignPackage {
    var quickPreview: String {
        """
        import SwiftUI
        import \(name)

        #Preview {
            Text("Start hike")
                .foregroundStyle(Theme.action.onPrimary)
                .padding()
                .background(Theme.action.primary, in: .capsule)
        }
        """
    }

    var readme: String {
        """
        # \(name)

        Add this folder as a local Swift package in Xcode and link the \(name) product to your app target.
        The package supports iOS and iPadOS 17+, macOS 14+, and Swift 6. It has no external dependencies.

        Paste this preview into a new Swift file in your app target and open the Xcode canvas.

        ```swift
        \(quickPreview)
        ```

        In UIKit and AppKit, use the same paths on `NativeTheme`, for example `NativeTheme.action.tint`.
        Let the platform resolve dynamic colors at display time. Re-resolve before caching raw components
        or CGColors when appearance or accessibility settings change.

        - [Color usage and platform mappings](Documentation/ColorUsage.md)
        - [Text contrast report](Documentation/ContrastReport.md)
        - [Preview sample](Documentation/ThemePreview.swift) — copy into a consuming app target and open
          the Xcode canvas on an iPhone, iPad or Mac destination. Compare both appearances and turn on
          Increase Contrast in the target system's accessibility settings.

        Keep ChromaManifest.json with the package. Put custom extensions in separate files. Regeneration
        checks owned files for manual edits and leaves other files alone.

        """
    }

    var usage: String {
        var document = """
            # Color usage

            Use `Theme.action.primary` with `Theme.action.onPrimary` on custom buttons. For a standard
            button, set `.tint(Theme.action.tint)` and allow the platform to manage pressed and disabled
            states. Prefer a native destructive role for irreversible actions. Use a symbol and label
            alongside each status. Keep native materials on translucent backgrounds.

            For fixed artwork, use `Theme.scale.primary.source` or `Theme.scale.primary.tone500`. The six
            families expose tones 50, 100 through 900 in steps of 100, and 950. Source preserves the seed.

            A System entry resolves on the destination platform. A hex value is an opaque sRGB color.
            Always use the public API for mixed rows. The catalog's unconditional Any color is a fallback
            when a token has a custom variant and a system-provided Light color.

            | SwiftUI | Light | Dark | Light increased | Dark increased | System mapping (UIKit / AppKit) |
            | --- | --- | --- | --- | --- | --- |

            """
        for token in Token.allCases {
            let values = Appearance.allCases.map { mode in
                switch system[token, mode] {
                case .color(let color): color.hex
                case .system: "System"
                }
            }
            let mapping =
                systemReferences(token).isEmpty
                ? "—" : token.platformNames.map { ".\($0.uiKit) / .\($0.appKit.rawValue)" } ?? "—"
            document += "| `Theme.\(token.rawValue)` | \(values.joined(separator: " | ")) | \(mapping) |\n"
        }
        return document
    }

    var contrastReport: String {
        let checks = system.contrastChecks
        let coverage = ContrastCoverage(checks)
        var report = """
            # Component contrast

            **\(coverage.measured) of \(coverage.total) checks measured** · \(coverage.passed) passed · \(coverage.failed) failed
            · \(coverage.needsVerification) to verify on device because they use system colors.

            Use 4.5 to 1 for normal text and 3 to 1 for essential graphics and control boundaries.
            Ratios use unrounded sRGB calculations before display rounding. The screen samples
            cannot predict system colors, materials or overlaid artwork. Verify these on each device.
            Passing these checks alone cannot establish accessibility for a whole interface.

            | Foreground | Background | Appearance | Minimum | Result |
            | --- | --- | --- | --- | --- |

            """
        for check in checks {
            var result = "Verify on device"
            if let value = check.ratio {
                let ratio = String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), value)
                result = "\(ratio)∶1 \(check.passes == true ? "Pass" : "Fail")"
            }
            report +=
                "| \(check.foreground.rawValue) | \(check.background.rawValue) | \(check.appearance.rawValue) | \(check.minimum) | \(result) |\n"
        }
        return report
    }

    var previewSource: String {
        """
        import SwiftUI
        import \(name)

        private struct ThemeSample: View {
            @State private var downloads = true

            var body: some View {
                NavigationStack {
                    Form {
                        Section("Route") {
                            Text("Cascade Loop")
                                .foregroundStyle(Theme.text.primary)
                            Label("Trail open", systemImage: "checkmark.circle")
                                .foregroundStyle(Theme.status.success)
                            Toggle("Offline maps", isOn: $downloads)
                        }
                        Section("Actions") {
                            Button("Start hike") { downloads.toggle() }
                                .buttonStyle(.borderedProminent)
                                .tint(Theme.action.primary)
                            Button("Remove download", role: .destructive) { downloads = false }
                                .disabled(!downloads)
                        }
                    }
                    .formStyle(.grouped)
                    .tint(Theme.action.tint)
                    .navigationTitle("Trails")
                }
                .frame(minWidth: 280, minHeight: 320)
            }
        }

        #Preview("Light") { ThemeSample().preferredColorScheme(.light) }
        #Preview("Dark") { ThemeSample().preferredColorScheme(.dark) }

        """
    }
}
