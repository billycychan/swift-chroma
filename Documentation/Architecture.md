# Architecture

The SwiftUI app imports both local packages. ChromaIntelligence imports ChromaCore. Core can be built and distributed independently, with no UI, persistence, networking or model SDK dependency.

## Find a workflow

| Question | Start here |
| --- | --- |
| How does a color become a theme? | [Color contract](#color-contract), [scales](#perceptual-scales), [brand families](#brand-foundations), [role resolution](#semantic-resolution) |
| What happens to a prompt or image? | [On-device generation](#optional-intelligence), [image sampling](#image-sampling), [review](#creative-review) |
| Where does an edit live? | [Workspace](#workspace), [editing](#editing), [local library](#local-library) |
| What does the canvas measure? | [Preview](#preview), [contrast evaluation](#contrast-evaluation) |
| How does Chroma read and write files? | [Catalog import](#importing-asset-catalogs), [export](#export) |
| How do I check a change? | [Verification](#verification), [prompt evaluation](#prompt-evaluation), [release checklist](Release.md) |

## Color contract

- `RGB` stores three opaque, gamma-encoded sRGB bytes from 0 through 255. An initializer rejects any hex input other than six ASCII hex digits, optionally prefixed by one `#`. Output is uppercase `#RRGGBB`.
- `HSL` uses finite Double values over encoded sRGB. Hue wraps into [0, 360) degrees. Achromatic RGB gets hue zero. Saturation and lightness must be in [0, 1]. Convert to bytes by rounding to nearest, with ties away from zero. HSL lightness and saturation are not perceptual measurements. OKLCH uses its own value type.
- For [WCAG 2.2 relative luminance](https://www.w3.org/TR/WCAG22/relative-luminance.html), normalize and linearize each channel at the 0.04045 breakpoint. Contrast is (lighter + 0.05) / (darker + 0.05). Preserve precision until display.

## From intent to colors

`PaletteIntent` holds an HSL base, a harmony and a bounded creative direction. The engine returns five ordered swatches. The middle color is the base. Monochromatic keeps the hue fixed, analogous steps by 24°, complementary alternates by 180° and triadic uses offsets of ±120°. Vary lightness toward black and white. Extreme inputs can produce repeated colors, so the studio selects by position.

Manual generation advances hue by 137° per step and rotates harmony over a 360-step cycle. Without a selected base it skips a palette equal to the one currently displayed. A fixed base can repeat, especially for grays. Fixing both base and harmony leaves the sequence untouched. Prompt generation does not advance this sequence.

## Optional intelligence

The app injects one `PaletteIntentProvider` at startup. Availability and errors cross the boundary as domain values. A fresh on-device session interprets each description. Only the Apple adapter uses Foundation Models and its guided schema. It validates integer degrees from 0 through 359 and percentages from 0 through 100 before converting to HSL. A closed treatment enum maps the recommendation to the same Core strategies used by manual input. Given the same intent, both workflows return identical colors. Repeating a prompt can produce a different intent.

The main-actor observable studio model owns the palette, selection, prompt and pending task. Check availability at launch, activation and submission. Superseding a request, generating manually, closing the window or pressing Cancel invalidates the request ID and cancels the task. Late completions cannot change the palette, failure or progress state. A failure preserves the current selection.

Keep prompts local. Do not log them or route them to a fallback. A remote provider would require separate consent, credential handling and a privacy review before integration.

## Verification

Use Swift Testing for channel boundaries, malformed hex, color round trips, WCAG references, palette invariants and provider mapping. App tests use controlled continuations to complete requests out of order. No test should depend on inference quality or readiness.

For manual review, verify keyboard and mouse selection, copy and paste, resizing, focus, VoiceOver labels and appearance. Check the manual path with intelligence unavailable. On an eligible device try a prompt, then replace or cancel it. Report the OS version and distinguish real inference from deterministic checks. Building with a 26.0 deployment target alone cannot establish runtime compatibility on macOS 26.

## Perceptual scales

The inspector derives OKLCH from the selected sRGB bytes. Core shares the WCAG decoder, uses [Ottosson's D65 matrices](https://bottosson.github.io/posts/oklab/) in Double precision, and keeps raw linear channels until encoding. Lightness is in 0…1, chroma is absolute and nonnegative, and hue wraps in degrees. A neutral has no hue at or below the [0.000004 conversion threshold](https://www.w3.org/TR/css-color-4/#color-conversion-code).

Strict conversion returns nil outside sRGB with a 1e-6 tolerance for matrix residue. For each scale stop, reduce chroma at fixed lightness and hue by bisection, stopping at a 1e-6 interval or 24 iterations. This can mute saturated colors. It makes no claim of browser gamut mapping parity. Round once when encoding bytes.

Keep the exact source as close to the middle as possible and step lightness by 0.15. Moving the source near the ends avoids repeated black or white. Selection, harmony generation and pending prompts are independent of the popover.

## Editing

The editor keeps an RGB draft until Apply or Pin RGB. Hex entry and drops trim surrounding whitespace before strict RGB validation. Explicit edits override locks. Locks follow moved swatches and protect them during manual and prompt generation. The window undo manager restores the palette, all four appearances, title, selection and locks together. The system color sampler supplies one user-selected color. Convert it to sRGB and round to bytes before applying to the swatch or editor draft. Undo does not rewind the manual hue sequence. Editing or loading a palette cancels superseded requests.

## Interface colors and contrast

The palette editor and snippet export retain the five-role InterfaceTheme as an opaque light/dark sample of the semantic system. The primary text, background, surface, accent and button label correspond to text.primary, background.primary, surface.card, action.primary and action.onPrimary. A sample comparison is a scratchpad. Its six AA checks use primary text on two surfaces and the label on the accent for each appearance. Compare Theme also shows AAA and large-text thresholds. Pair Lab starts from a report row and resolves the background before checking whether its label needs a pin. Both send drafts to the report for review before a single undoable edit. These are illustrations when the input was a system color.

The table reset and default Chroma snippet import suggestions share the `ThemeRole.token` mapping. Reset clears overrides for just those five roles in standard Light and Dark in one undoable change. The inspector and table compare edited RGB bytes with the displayed sample before replacing a native reference. This preserves both automatic and pinned system references on unchanged submissions, even when AppKit displays a different sample from Core.

The authoritative checks and exported report use semantic values across all four appearances. See Contrast evaluation below. Use the destination app to validate Dynamic Type, materials, platform-specific color resolution and assistive technologies.

## Local library

Saved projects use the version 3 library at Chroma/Palettes.json in Application Support. Store all five creative inputs, selection, locks, harmony constraints, module name, generator version and every resolved token/appearance with explicit pin flags. Restore pins before evaluating generated dependents. Freeze any saved result that the generator cannot reproduce. Version 1 swatches and version 2 paired themes remain readable. Invalid or duplicate keys, unsupported references or versions, malformed colors and invalid indices block writes. Replace the library atomically. Never save prompts, source files, AI sessions or destination permissions.

## Prompt evaluation

The studio captures options when a request starts. An explicit selected base takes precedence over the first standalone #RRGGBB in the prompt, then the model’s HSL suggestion. A harmony override replaces the suggested harmony. Locks take precedence over generated bytes. No local control triggers fallback inference.

For qualitative review on an eligible Mac, try each example three times. Record the OS and a short assessment rather than storing user text. Check that lavender mist stays cool and muted, citrus and blue convey opposition, monochrome ink stays near neutral, and sandstone feels warm. Separately verify an explicit hex, a locked center and cancellation. Report errors and variability without treating exact color choices as fixed expectations.

## Export

The [Swift file picker](../Chroma/Studio/SwiftFileSheet.swift) defaults to the last focused role or source. `SwiftSelection` holds a prefix and a set of roles and swatches. `SwiftColors` orders the selection deterministically and generates a SwiftUI extension plus UIKit and AppKit accessors. It shares platform names with the package exporter. Fixed swatches use sRGB. Roles preserve all four appearances and native references.

`SwiftFileRecord` stores the selection, exported values and source digest. Review compares the draft with the last export. New files use exclusive creation. Before replacing an existing file the writer checks its type and digest inside a coordinated write and replaces it atomically. The generator never edits the Xcode project.

The advanced package picker can create a package. Existing destinations return a read-only review before any update. The writer compares the verified ColorUsage table against the draft across all four appearances. An unknown table falls back to file changes. Confirmation binds the destination and both manifest digests. The writer rechecks ownership during installation.

The app injects a local bookmark store. Opting in saves an app-scoped bookmark for a Swift file or package folder in user defaults. Swift files also keep the last export record there. Snapshots may contain separate file and package UUIDs. Explicit commands resolve bookmarks and refresh stale permissions. Forgetting a destination removes its entry without editing snapshots or generated files.

The [Swift package exporter](Export.md) owns the full semantic API, native providers, adaptive assets, reports and regeneration manifest. Legacy snippet export can use the five swatches or the five pairs of resolved role colors. Prefixes begin with an ASCII letter and contain at most 40 letters or digits. CSS hex remains uppercase. SwiftUI uses numeric fractions, and JSON uses [design token color values](https://www.designtokens.org/tr/2025.10/color/) with normalized components. Each [Xcode color set](https://developer.apple.com/library/archive/documentation/Xcode/Reference/xcode_ref-Asset_Catalog_Format/Named_Color.html) has a universal opaque sRGB value. A theme adds a dark luminosity variant to the same set. The catalog companion resolves names in the app bundle. The legacy SwiftUI snippet uses an environment-resolved color pair. CSS overrides properties for dark mode and JSON groups tokens by appearance. Stage the new catalog beside its destination and move it into place without replacing existing work. The sandbox grants read and write access to user-selected locations only.

## Image sampling

Decode the first frame on a background executor using Image I/O. Limit the thumbnail to 160 pixels on its longest side and draw it into sRGB. Ignore alpha below 128 and unpremultiply the rest. In Core, group pixels by four bits per channel and choose the largest bucket first. Weight remaining buckets by population and squared distance from the nearest selected OKLab color. Keep a stable tie order and exclude very similar candidates. If fewer than five remain, mark supplemental shades generated from the dominant color. Discard the image and URL on dismissal.

## Presentation and release

The inspector derives shade names locally from OKLCH hue, chroma and lightness. These labels describe approximate color families. They never replace the exact hex value. The app uses a native toolbar and sheet presentations, with one shared canvas, a token browser and a four-appearance inspector. Static Xcode previews cover the main window and secondary panels. See the [release checklist](Release.md) for privacy assumptions and local signing.

## Brand foundations

A hex seed produces five named sRGB swatches and a low-chroma neutral. Companion hues rotate in OKLCH. Grays remain neutral. The eleven-stop scale uses nominal lightness targets from 0.975 to 0.19, assigns the exact seed to the nearest stop and spreads the shift across neighboring stops. Each tone is gamut-mapped before rounding. The swatch inspector displays both scales light to dark. It reverses only the presentation of the five quick shades, preserving the order used for image extraction.

## Semantic resolution

The authoritative studio state is a DesignSystem value. Every token has a stable path and four explicit variants. Resolution proceeds from a family to a brand color, action and finally its label. An override masks only its own token and appearance. Even a value equal to the default stays pinned until reset. System is a reference with preview samples for the original five-role editor. Legacy saved RGB pairs become explicit overrides. Opaque values qualify for exact contrast measurements. Native references can supply estimates. The studio registers a single undo operation for rebases and multi-token changes.

## Workspace

The first launch shows `WelcomeView` in the studio window. `FirstPalette` uses the expressive brand treatment locally. It keeps the last valid preview during hex edits and only produces a direction proposal for a valid input. The paired Summit actions use the same semantic colors and opaque text contrast calculation as the studio. No prompt or provider request is involved.

Applying a first palette uses the normal undoable direction workflow. Applying or skipping sets `studio.didFinishWelcome` in app preferences. Closing the window before either choice leaves onboarding available on the next launch. The draft stays in memory and only an explicit snapshot saves a project. The Help command opens a separate draft and routes it through direction review to protect existing locks and pins.

The token browser, canvas, inspector, palette editor and package export read one window-owned StudioModel. Search, selection, appearance, comparison and panel visibility stay outside project history. Inspecting a component selects its token and appearance without changing the system. A committed edit, drop, tone or reset follows the same undo path. Search indexes the resolved values for the active appearance and excludes illustrative RGB samples for native references.

The sidebar groups all 46 roles in declaration order. Search temporarily replaces the map. In compact windows the inspector shares the sidebar and opens on selection. The source strip spans the window. Summit zoom stays local to the canvas. Hover and keyboard focus temporarily outline the corresponding elements without changing the active selection. The canvas and inspector use token identity even when two resolved values match.

The native Settings scene shares local AppStorage preferences with studio views. ChromaApp injects the on-device provider for availability and applies the app appearance to both scenes. StudioView copies preview defaults into a new model. ExportSheet copies snippet defaults into local editing state. Library sorting runs on filtered results before collection grouping. Copy preferences use the same formatter as the sample. See the [preference inventory](Settings.md).

The Workspace pane manages workspace material, visibility, lighting, palette glow and grid. Neutral workspace temporarily overrides material, glow and grid without clearing their stored values. A clear window background lets AppKit composite the desktop behind the workspace. Frosted and Glass use behind-window blending. Clear omits the blur. Reduce Transparency forces a solid workspace without discarding preferences. The background and panels sit behind color samples and device content. These settings stay outside StudioModel, undo, saved projects and export.

## Preview

Summit uses the same daylight illustration and thumbnail crops in every palette and appearance. The artwork is independent of semantic tokens. Interface controls, surfaces and text still resolve through the active design system.

Summit shares an ephemeral session across both canvases and reads the active DesignSystem on every edit. The three screens share semantic components and have distinct desktop and phone layouts. A screen inventory drives inspector links and includes conditional content. The in-view dots narrow that inventory to the active route, filtered rows, bookmark actions and name field. The phone layouts use 21 roles across states and Mac adds four. Roles without placements are identified separately, including brand inputs that drive unpinned actions.

In inspect mode separate hit areas expose ink, fill, dividers and card edges. In interaction mode the controls update the example session only. The map, inspector and canvas share SummitPaint. AppKit references resolve with the requested NSAppearance. Translucent samples use a stable window-colored backing in the map and their actual surface in the preview. The iPhone simulation cannot run UIKit on the Mac. Preview samples can only inform estimates. Artwork and the window-backed swatch never enter the contrast calculation.

The Semantic Color Gallery shares the live design system and appearance controls with Summit. `GallerySection.catalog` orders the [samples](Gallery.md). Each sample uses a tree of `GalleryNode` values for rendering and explicit role lookup. Native SwiftUI samples receive the action tint and leave internal painting to macOS. The role map reports coverage across the whole catalog. Inspector navigation targets a section and sample index so the canvas can find the matching row at the current width. A lazy stack keeps each light and dark pair in the same row. A scroll bookmark records the first visible row for column changes. Updating it does not invalidate the canvas. Each layout captures a `GalleryColors` instance for the current design system. It resolves each token once per appearance on demand. A palette change creates a new instance.

## Contrast evaluation

Inspecting a report row prefers a screen using both roles. While highlighting a conditional control, Summit uses a temporary example with the relevant badge, placeholder or swipe action exposed. Hiding highlights restores the interactive session, including filters, saved trails and typed text.

ChromaCore evaluates 38 relationships in each of four appearances. `ContrastCheck` keeps confidence independent of `ContrastVerdict`. An unrounded ratio determines whether a pair meets its target. The app displays a less-than sign when a failing value would round up to the target. `ContrastCoverage` counts exact, platform, preview and unavailable rows separately.

| Confidence | Evidence | Verdict |
| --- | --- | --- |
| Exact | Opaque semantic RGB on both sides | Meets or below target |
| Mac estimate | Every dynamic input resolved to sRGB under the requested AppKit appearance | Meets or below target |
| Preview estimate | One or more dynamic inputs use the representative sample | Meets or below target |
| Unavailable | A translucent background lacks a known opaque backing | None |

The studio resolves AppKit colors locally using the canvas appearance mapping and passes a transient value snapshot into Core. Fractional encoded sRGB channels survive source-over composition until linearization. Summit draws its search fill over `background.primary`, then draws the foreground over the composed fill. Never assume a window background for an unknown layer. Swatches round to bytes for display. Snapshots never replace semantic references or enter saved projects. Exports and catalog import previews use deterministic representative samples.

`ContrastIssue` groups actionable failures by editable role, preferring pinned colors and then the foreground. Pure platform defaults are separate. Selection includes the selected role as foreground, background or known backing. Pair Lab re-evaluates the draft with the same snapshot, including automatic dependents. Choosing a different color for a native assignment explicitly proposes a fixed value.

The repair search moves in both directions at 1/512 OKLCH lightness intervals, gamut maps and tests the encoded candidate. Every accepted change must resolve a failure, preserve passing rows and avoid worsening other failures in that appearance. Only resolved RGB assignments can change. A selected repair stays in one appearance. Batch repair stops at a fixed point. Conflicts can remain for Pair Lab. The review shows pins, affected screens and before-and-after ratios. Applying creates one undo operation.

## Creative review

Brand editing and direction review share a window sheet. Going back from the review preserves the entered seed and selected family.

The proposal carries a seed, an optional ordered source palette and optional harmony and treatment recommendations. Brand, image, shuffle and prompt workflows share one resolution path. The Original option keeps sample ordering. A direction makes the seed primary, derives OKLCH companions and applies locked positions before resolving pinned semantic roles. The UI compares the resulting system against the current one. The studio commits a reviewed draft in a single undo group. Late or canceled provider results cannot present proposals.

## Importing asset catalogs

The importer reads universal opaque sRGB colors off the main actor with temporary sandbox access. It bounds traversal at 50,000 entries, 1 MiB per metadata file and 32 MiB of color metadata in total. It avoids links and skips image and data sets. The parser handles normalized components and two-digit hex bytes. Any maps to Light. It preserves explicit luminosity and contrast traits, including Chroma’s mixed-reference marker. Unsupported sets remain visible with a reason and cannot be applied.

Suggestions match normalized Swift paths, parent groups and common aliases. Duplicate four-slot signatures are informational. Several sources claiming one token block Apply. Unassigned slots retain their prior assignments. Changing a mapped parent can still change automatic children. Review the resolved diff and contrast table before committing all mappings in one undo step. Source paths never become regeneration destinations.
