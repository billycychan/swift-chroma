# Chroma settings

Choose **Chroma → Settings** (⌘,). The window reopens to the last pane you used. **Restore Defaults** resets only that pane. Your snapshots, color choices, and export destinations stay intact.

To see your colors against a plain background, turn on **Neutral workspace**. Turn it off to restore your material, glow, and grid. Reduce Transparency takes priority over translucent materials.

## Defaults by pane

| Pane | Preference and default | When it applies |
| --- | --- | --- |
| General | Appearance **System** | Both windows immediately. Light and Dark override macOS for Chroma. |
| General | Sort snapshots by **Newest first** | Within each collection after search and filtering. Name uses natural ordering. Favorites first preserves relative order. |
| Workspace | Neutral workspace **off**, material **Frosted** | Immediately. Neutral masks material, glow and grid. Reduce Transparency masks material. |
| Workspace | Background visibility **70%**, wallpaper lighting **0%** | On translucent materials. Lighting spans −100% to 100%. |
| Workspace | Palette glow **35%**, canvas grid **on** | Immediately on the canvas and sample swatches’ backdrop. |
| Previews | Canvas **Summit**, device **iPhone**, screen **Detail** | New studio session. Summit choices remain available if you start in Gallery. |
| Previews | Appearance **Light**, compare **off**, increased contrast **off** | New studio session. Accepting a first palette in Welcome opens its comparison using the system contrast preference. |
| Previews | Gallery card width **Standard** | Live. Spacious reserves more room per card and fits fewer columns when needed. |
| Copy & Export | Quick Copy **Hex**, lowercase **off** | Studio ⇧⌘C and the palette editor until overridden there. Casing applies only to hex. Explicit hex commands and drag payloads keep their existing formats. |
| Copy & Export | Content **Theme**, format **Standalone SwiftUI**, prefix **Chroma** | New snippet sheets. Use 1–40 ASCII letters or digits starting with a letter. Invalid edits retain the last valid prefix. |

Open **General** to check Apple Intelligence availability without sending a prompt. Resetting a pane leaves Welcome unchanged.

## What stays in the workflow

- Palette generation, harmony, locks, pins, assignments and contrast decisions belong to the work in progress. A preference change should never rewrite the design system or add an undo step.
- Search, library filtering, inspection, zoom, device interaction and comparison are contextual. A launch choice seeds a session once. Changing a preview in the studio leaves that choice alone.
- Package configuration, import sources and export destinations remain explicit. The snippet prefix cannot rename a Swift package or change a saved project.
- Welcome remains accessible from its existing menu command. System accessibility settings take precedence and need no matching preference.

## Design notes for contributors

[Apple’s Settings guidance](https://sosumi.ai/design/human-interface-guidelines/settings) and the [SwiftUI Settings scene](https://sosumi.ai/documentation/swiftui/settings) informed the toolbar, keyboard shortcut and pane restoration. [Things](https://culturedcode.com/things/support/articles/2785159/) groups a shortcut with its task. [Raycast](https://manual.raycast.com/settings) supports searching a larger inventory. [Xcode](https://sosumi.ai/documentation/xcode/customizing-your-workspace-using-themes) and [Sketch](https://www.sketch.com/docs/interface-and-settings/mac-app-settings/canvas/) informed the separation of workspace appearance from content. [Final Cut Pro](https://support.apple.com/guide/final-cut-pro/playback-settings-verb8e60ab7/mac), [Logic Pro](https://support.apple.com/en-kw/guide/logicpro/lgcp53689108/10.7/mac/11.0) and [Pixelmator Pro](https://support.apple.com/en-ca/guide/pixelmator-pro/pix9147b23db/4.4/mac/26) provided examples of task-specific settings and project boundaries.

Three rendered sketches explored switching from hex to SwiftUI. The compact pane kept export visible but gave no evidence of the resulting syntax. Search narrowed the list but hid the neighboring export controls. The live sample exposed the output and also revealed clipping at narrow widths. The final design uses four named panes, wrapping selectable code, a working sample copy button and a shared canvas renderer.

## Verification

Use a separate defaults domain for manual checks. Switch appearance, adjust the backdrop, enable Neutral, then turn it off and verify the original settings return. Confirm Solid disables both wallpaper sliders while leaving glow available. Change the launch canvas and reopen the studio. Try an invalid prefix after a valid one, reopen the export sheet and check its filename. Reset one pane and check the remaining panes and saved work.

StudioPreferencesTests covers isolated defaults, reopening, malformed data, scoped resets, source formatting, library ordering and column thresholds. WorkspaceTests covers material overrides.

### Workspace rendering cost

An isolated Debug NSHostingView drove 21 glow values at 25 ms intervals, flushing the window after each. Median process CPU time over five sweeps was 155 ms for the old 384 × 392 controls, 206 ms for the first grouped preview and 182 ms for the final 530 × 505 pane. Combining the gradient and dots into one row removed duplicate swatches. The larger pane with the live preview still cost roughly 1.3 ms more CPU per change than the original. This measures the pane alone, excluding studio rendering, and does not measure frame rate.
