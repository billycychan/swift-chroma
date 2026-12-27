# Chroma

Chroma is a local Mac studio for turning colors into an adaptive theme for an Apple app. A single color or a palette can also be the finished result.

## From a starting color to a deliverable

1. Start with a brand color, generate a palette, extract colors from an image or map an existing asset catalog. On supported Macs a description can suggest a starting point.
2. Edit the five source colors and assign semantic roles. Locks preserve swatches during generation and move with them when reordered. Pins preserve the chosen value or platform reference for a role in one appearance.
3. Compare standard and increased-contrast appearances on Summit’s iPhone and Mac layouts. Inspect components, try a pair and review the effect of changes. Verify native colors in the destination app.
4. Save a local snapshot to revisit the work. Copy a color, export a palette or five-role theme, or generate the full adaptive Swift package.

## Boundaries

Manual tools work without Apple Intelligence. Chroma has no accounts, analytics, third-party models, cloud library or tracking. Perceptual scales preserve the source and target OKLCH lightness steps. They do not guarantee equal perceived differences. Contrast checks cover opaque pairs. They do not certify an entire interface.

## Decisions that need usage evidence

The repository establishes what each workflow supports. It contains no adoption measurements or observed task outcomes for the choices below. Retain these capabilities for now. The questions below describe research still to do.

| Decision | Repository evidence | What would change the decision |
| --- | --- | --- |
| Keep prompts optional and deterministic generation independent | [Provider tests](../Packages/ChromaIntelligence/Tests/ChromaIntelligenceTests/ApplePaletteProviderTests.swift) cover validation and availability. [StudioModel](../Chroma/Studio/StudioModel.swift) routes prompt and manual proposals through the same review. | Compare equivalent briefs using Brand, Generate, image and prompt in varied order. Record time to an accepted result, manual corrections and which choices survive export. Give prompts more prominence only if they improve the finished result or reduce effort. Include a Mac without Apple Intelligence. |
| Keep CSS, JSON, standalone SwiftUI and catalog output alongside the package | [Snippet rendering](../Chroma/Export/PaletteExport.swift) supports several destinations. The [package](Export.md) preserves all roles and native references. [M11](Roadmap.md) explicitly preserves legacy formats. | Observe integration and a second export after an edit. Record which files enter the project and whether reduced scope causes rework. Establish a migration path for any dependent projects before retiring a format. |
| Keep collections and favorites as optional snapshot metadata | [Library search](../Chroma/Library/LibrarySheet.swift) uses these fields for retrieval. [Library tests](../ChromaTests/LibraryTests.swift) include legacy metadata. | Ask people to find an older variant among similar names. Record library size, retrieval method, time and wrong opens. Simplify controls only if search alone works as well. Preserve stored metadata. |
| Keep saving explicit | [Project tests](../ChromaTests/ProjectTests.swift) cover reopening and saving separate snapshots. [Storage](../Chroma/Library/PaletteLibrary.swift) writes on explicit changes. | Ask what will return after save, reopen, edit and quit, using disposable work. If expectations diverge, compare an unsaved-work warning with recovery. Decide what may persist and for how long before changing storage. |

## Next observations

Begin with the participant’s actual deliverable. Observe where they start and when they consider the task complete before suggesting a tool. Record a task outcome and the observed obstacle separately from the participant’s explanation. Use disposable examples and avoid collecting prompts, images, private project files or library contents.

- Ask the participant to predict a swatch move, a generated change, a system edit and a table reset. Check whether they can locate and recover the affected role and appearance.
- Ask which checks the report measured, which examples use samples and what remains to verify on device. Follow through on an unresolved pair in an app.
- Compare Preview states and Play on a real styling problem. Record issues found only through interaction. Check whether the map, search or a smaller set of roles helps locate the fix.
- Observe whether alternate directions, quick shades, Compare Theme and custom workspace settings affect completion, visual comfort or accessibility before reducing those options.

See [architecture](Architecture.md), the [roadmap](Roadmap.md) and [release checklist](Release.md).
