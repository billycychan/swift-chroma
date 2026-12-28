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
        - [Component contrast](Documentation/ContrastReport.md)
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
        let issues = ContrastIssue.grouped(checks)
        var report = """
            # Component contrast

            \(coverage.total) checks · \(coverage.measured) exact · \(coverage.preview) preview estimates · \(coverage.unavailable) unavailable

            ## Below target

            """
        if issues.isEmpty { report += "No custom or overridden pairs below target.\n" }
        for issue in issues {
            report += "- `\(issue.id.rawValue)` · \(issue.checks.count) below target\n"
        }
        report += """

            ## All checks

            Exact ratios use opaque sRGB values. Preview estimates use Chroma’s representative
            samples for dynamic colors so this file stays reproducible across Macs. The Mac canvas
            uses local AppKit estimates, which can differ. Native references stay dynamic.
            Results use unrounded ratios at 4.5∶1 for text and 3∶1 for essential graphics.
            Estimates do not certify compliance. Materials, artwork and actual control states can vary.

            | Foreground | Background | Appearance | Target | Source | Ratio | Result |
            | --- | --- | --- | --- | --- | --- | --- |

            """
        for check in checks {
            report +=
                "| \(check.foreground.rawValue) | \(check.background.rawValue) | \(check.appearance.rawValue) | \(check.minimum) | \(check.confidence.title) | \(check.ratioText) | \(check.resultText) |\n"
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
