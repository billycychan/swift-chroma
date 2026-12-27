# Roadmap

## Implemented

**M0 · Foundation** — Native five-swatch studio, copy and inspection, deterministic sRGB/HSL generation, contrast math, optional on-device intent generation and local validation scripts.

**M1 · Perceptual scales** — Inspect OKLCH and copy any of five gamut-mapped sRGB shades.

**M2 · Palette editing** — Edit hex and RGB, lock or move colors and undo changes.

**M3 · Contrast** — Assign preview roles, compare surfaces and check WCAG AA and AAA text thresholds.

**M4 · Library** — Save named snapshots locally, organize by collection, search and favorite palettes.

**M5 · Guided prompts** — Try examples, constrain the harmony and preserve a chosen base color.

**M6 · Developer export** — Preview and copy code or save CSS, SwiftUI, JSON tokens and Xcode color assets.

**M7 · Image palettes** — Sample local image thumbnails, review the colors and identify generated shades.

**M8 · Local release preparation** — App icon, bundled privacy manifest, archive script and [release checklist](Release.md). Team signing, pricing and publication remain owner decisions.

## Apple design system studio

The paired theme editor, contrast suggestions, screen sampler and two example screens shipped after M8. Preserve those workflows while building the following milestones. Each item includes its prerequisite, scope, main risk and acceptance check.

- [x] **M9 · Foundations** (M1, M2). Enter a single hex locally, derive six named brand families, inspect and copy eleven OKLCH tones. Verify deterministic output, fixed identities, exact source preservation, strict lightness order at gamut extremes and undo.
- [x] **M10 · Semantic engine** (M9). Resolve named tokens for both appearances at standard and increased contrast. Check explicit system, generated and custom assignments, including overrides matching a default, dependent rebasing and undo.
- [x] **M11 · Production export** (M10). Generate an independent Swift package with adaptive assets, SwiftUI, UIKit and AppKit access, usage guidance, preview and contrast report. Verify resource lookup and compile disposable iOS, iPadOS and macOS consumers with Xcode. Preserve legacy formats.
- [x] **M12 · Workspace** (M10, M11). Make the canvas central with searchable navigation, inspector, source controls and focused mode. Inspect keyboard access, direct selection, compact layout, undo and the path to export.
- [x] **M13 · Preview** (M12). Build Summit List, Detail and Settings for phone and desktop with comparison, increased contrast, token inspection and usage highlighting. Render all six layouts, check shared edits and keep simulated platform differences explicit.
- [x] **M14 · Accessibility** (M10, M13). Measure meaningful component pairs and mark runtime-dependent pairs for review. Verify threshold edges, alternative repairs, related failures, change review, undo and exported reports against encoded bytes.
- [x] **M15 · Projects** (M11, M12, M14). Preserve creative inputs, overrides and resolved snapshots. Validate migration, corruption protection, stable package names, unchanged re-export, conflict detection and safe recovery. Keep legacy libraries readable.
- [x] **M16 · Creative directions** (M9–M15). Offer Essential, Expressive and Tonal treatments, local image input and bounded on-device prompt intent. Preview impacts before applying. Verify equivalent resolution paths, cancellation, preserved manual choices and stable APIs.
- [x] **M17 · Asset import** (M15, M16). Review and map existing catalogs, diagnose omissions, duplicates and contrast risks. Verify round trips, unsupported variants and original file protection. Finish with an integrated regression and release review.

### Verification and commit discipline

Each milestone gets a dedicated Conventional Commit, including tests and updated documentation. Review staged paths and run `git diff --cached --check` plus `./Scripts/check.sh --build-only` for strict lint, app and test-target compilation. Run `./Scripts/check.sh` only with fresh, explicit approval per invocation. Record the actual verification scope with each milestone. Use static SwiftUI previews for layout inspection and package consumer builds for export. At completion review the entire checklist, verify the archive with `./Scripts/archive.sh` and distinguish manual device and assistive-technology checks from automated evidence.

### Integrated build review

Xcode 27.3 (27C47) and Swift 6.4.4 produced the following local results.

| Evidence | Result |
| --- | --- |
| `./Scripts/check.sh --build-only` and Xcode Analyze | Strict Swift lint, both packages, app, test targets and static analysis passed. |
| `./Scripts/build-design-package.sh` | The disposable consumer compiled the generated preview and native accessors on macOS and generic iOS targeting iPhone and iPad. Both package bundles contained compiled asset catalogs. |
| Static SwiftUI previews | Reviewed List, Detail and Settings in phone and desktop layouts, light and dark comparisons, increased contrast, conditional highlights and compact export access. |
| `./Scripts/archive.sh` | The ad hoc archive contains arm64 and x86_64 binaries. Code signing, app icon and privacy manifest checks passed. The sandbox and user-selected file permissions are present. |

The [release checklist](Release.md) tracks the remaining manual checks for actual device rendering, VoiceOver, keyboard navigation, sandbox picker behavior and live Apple Intelligence quality. Distribution signing and publication are outside this local review.

### Milestone results

**M9 verification** — Strict lint, all build targets and 54 tests passed. The scale suite covers all six families over a 216-color sample of the sRGB cube.

**M10 verification** — All targets compiled and 61 tests passed, including matching overrides, dependency propagation, native references and undo.

**M11 verification** — Strict lint, all targets and 66 tests passed. A disposable package consumer compiled for macOS and generic iOS with iPhone and iPad device families.

**M12 verification** — Strict lint, app and test-target builds and 68 tests passed. Reviewed light, dark and 680-point static layouts. Token lookup and appearance selection have regression coverage.

**M13 verification** — Strict lint, builds and 69 tests passed. Rendered all six layouts in light and dark, including increased-contrast settings. Xcode previews confirmed the compact export button and desktop toolbar.

**M14 verification** — Strict lint and builds passed. All 75 tests passed, covering encoded thresholds, foreground and fill alternatives, conflict handling, conditional preview state, cross-device edits and single-step undo. Reviewed the resulting highlights in both appearances.

**M15 verification** — Strict lint, app and test builds, Apple platform package consumer builds and 80 tests passed. Verified legacy migration, exact pins, no-op exports, custom file preservation, conflicts, links and rollback after an injected write failure.

**M16 verification** — Strict lint, builds and 84 tests passed. Confirmed seed retention, bounded intent mapping, equivalent input resolution, cancellation, pin and lock preservation and undo. Reviewed the direction chooser in a static preview. Live model quality requires an eligible Mac.

**M17 verification** — Strict lint, builds and all 89 tests passed across ChromaCore (39), ChromaIntelligence (4) and the app (46). All five catalog cases passed, covering mixed adaptive round trips, conflicting mappings, unsupported sets, original bytes, symbolic links, contrast review and undo. The integrated build and release checks above used the same sources.

**Feature audit verification** — One run of `./Scripts/check.sh` at `a6174dd` passed strict lint, the app build and all 122 tests across ChromaCore (41), ChromaIntelligence (4) and the app (77). The run included all 19 regression tests added since `2015793` (one Core and 18 app tests). These automated checks leave live model quality, device rendering and usability research open.
