# Architecture

The SwiftUI app imports both local packages. ChromaIntelligence imports ChromaCore. Core can be built and distributed independently, with no UI, persistence, networking or model SDK dependency.

## Color contract

- `RGB` stores three opaque, gamma-encoded sRGB bytes from 0 through 255. An initializer rejects any hex input other than six ASCII hex digits, optionally prefixed by one `#`. Output is uppercase `#RRGGBB`.
- `HSL` uses finite Double values over encoded sRGB. Hue wraps into [0, 360) degrees. Achromatic RGB gets hue zero. Saturation and lightness must be in [0, 1]. Convert to bytes by rounding to nearest, with ties away from zero. HSL lightness and saturation are not perceptual measurements. Keep future OKLCH units in a separate type.
- For [WCAG 2.2 relative luminance](https://www.w3.org/TR/WCAG22/relative-luminance.html), normalize and linearize each channel at the 0.04045 breakpoint. Contrast is (lighter + 0.05) / (darker + 0.05). Preserve precision until display.

## From intent to colors

`PaletteIntent` holds an HSL base and one harmony. The engine returns five ordered swatches. The middle color is the base. Monochromatic keeps the hue fixed, analogous steps by 24°, complementary alternates by 180° and triadic uses offsets of ±120°. Vary lightness toward black and white. Extreme inputs can produce repeated colors, so the studio selects by position.

Manual generation advances hue by 137° per step and rotates harmony over a 360-step cycle. It skips a palette equal to the one currently displayed. Prompt generation does not advance this sequence.

## Optional intelligence

The app injects one `PaletteIntentProvider` at startup. Availability and errors cross the boundary as domain values. A fresh on-device session interprets each description. Only the Apple adapter uses Foundation Models and its guided schema. It validates integer degrees from 0 through 359 and percentages from 0 through 100 before converting to HSL. Given the same intent, both workflows return identical colors. Repeating a prompt can produce a different intent.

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

The editor keeps an RGB draft until Apply. Explicit edits override locks. Locks follow moved swatches and protect them during manual and prompt generation. The window undo manager restores the palette, title, selection and locks together. Undo does not rewind the manual hue sequence. Editing or loading a palette cancels superseded requests.

## Contrast

Compare opaque text, surface and accent roles against [WCAG 2.2](https://www.w3.org/TR/WCAG22/#contrast-minimum). The selected surface drives all four AA and AAA text checks. The opposite black or white surface shows how the text and accent behave across appearances. Ratios are rounded only when displayed. Each accent gets the higher-contrast black or white label. The previews do not change the palette or certify an entire interface.

## Local library

Save creates a snapshot of the five hex values with a UUID, name, optional collection and favorite flag. The library lives in Chroma/Palettes.json under the sandbox’s Application Support directory. A versioned JSON file and atomic replacement suit small collections. Reconsider SwiftData if the size or query workload grows. A decode or validation failure blocks writes until a successful reload. Restoring a snapshot clears locks. The library never stores prompts, source images or AI sessions.

## Prompt evaluation

The studio captures options when a request starts. An explicit selected base takes precedence over the first standalone #RRGGBB in the prompt, then the model’s HSL suggestion. A harmony override replaces the suggested harmony. Locks take precedence over generated bytes. No local control triggers fallback inference.

For qualitative review on an eligible Mac, try each example three times. Record the OS and a short assessment rather than storing user text. Check that lavender mist stays cool and muted, citrus and blue convey opposition, monochrome ink stays near neutral, and sandstone feels warm. Separately verify an explicit hex, a locked center and cancellation. Report errors and variability without treating exact color choices as fixed expectations.

## Export

Export uses the final five sRGB byte triples. Prefixes begin with an ASCII letter and contain at most 40 letters or digits. CSS hex remains uppercase. SwiftUI uses numeric fractions, and JSON uses [design token color values](https://www.designtokens.org/tr/2025.10/color/) with normalized components. Each [Xcode color set](https://developer.apple.com/library/archive/documentation/Xcode/Reference/xcode_ref-Asset_Catalog_Format/Named_Color.html) has one universal opaque sRGB value. Stage the new catalog beside its destination and move it into place without replacing existing work. The sandbox grants read and write access to user-selected locations only.

## Image sampling

Decode the first frame on a background executor using Image I/O. Limit the thumbnail to 160 pixels on its longest side and draw it into sRGB. Ignore alpha below 128 and unpremultiply the rest. In Core, group pixels by four bits per channel and choose the largest bucket first. Weight remaining buckets by population and squared distance from the nearest selected OKLab color. Keep a stable tie order and exclude very similar candidates. If fewer than five remain, mark supplemental shades generated from the dominant color. Discard the image and URL on dismissal.

## Presentation and release

The inspector derives shade names locally from OKLCH hue, chroma and lightness. These labels describe approximate color families. They never replace the exact hex value. The app uses a native toolbar and sheet presentations, with one work surface for five colors. Static Xcode previews cover the main window and secondary panels. See the [release checklist](Release.md) for privacy assumptions and local signing.
