import ChromaCore
import Foundation

extension DesignPackage {
    var readme: String {
        """
        # \(name)

        Add this folder as a local Swift package in Xcode and link the \(name) product to your app target.
        The package supports iOS and iPadOS 17+, macOS 14+, and Swift 6. It has no external dependencies.

        ```swift
        import SwiftUI
        import \(name)

        struct Welcome: View {
            var body: some View {
                Text("Welcome")
                    .foregroundStyle(Theme.text.primary)
                    .padding()
                    .background(Theme.surface.card, in: .rect(cornerRadius: 16))
            }
        }
        ```

        In UIKit and AppKit, use the same paths on `NativeTheme`, for example `NativeTheme.action.tint`.
        Let the platform resolve dynamic colors at display time. Re-resolve before caching raw components
        or CGColors when appearance or accessibility settings change.

        - [Color usage and platform mappings](Documentation/ColorUsage.md)
        - [Text contrast report](Documentation/ContrastReport.md)
        - [Preview sample](Documentation/ThemePreview.swift) — copy into a consuming app target and open
          the Xcode canvas on an iPhone, iPad or Mac destination. Compare both appearances and turn on
          Increase Contrast in the target system's accessibility settings.

        Chroma regenerates this package. Keep application-specific extensions and adaptations in your app.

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
        var report = """
            # Normal text contrast

            AA requires at least 4.5 to 1. Decisions use the unrounded ratio for each opaque sRGB pair.
            Verify system colors, control states, artwork and translucent surfaces in the actual app.
            These checks alone cannot establish accessibility for a whole interface.

            | Foreground | Background | Light | Dark | Light increased | Dark increased |
            | --- | --- | --- | --- | --- | --- |

            """
        let pairs: [(Token, Token)] = [
            (.actionOnPrimary, .actionPrimary), (.actionOnSecondary, .actionSecondary),
            (.textPrimary, .backgroundPrimary), (.textPrimary, .surfaceCard),
            (.textSecondary, .surfaceCard), (.selectionForeground, .selectionBackground),
        ]
        for (ink, base) in pairs {
            let results = Appearance.allCases.map { mode -> String in
                guard case .color(let text) = system[ink, mode],
                    case .color(let fill) = system[base, mode]
                else { return "Verify on device" }
                let contrast = TextContrast(text, on: fill)
                let ratio = String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), contrast.ratio)
                return "\(ratio)∶1 \(contrast.normalAA ? "Pass" : "Fail")"
            }
            report += "| \(ink.rawValue) | \(base.rawValue) | \(results.joined(separator: " | ")) |\n"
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
