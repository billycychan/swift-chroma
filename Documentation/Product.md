# Product decisions

Chroma is a local Mac studio for turning colors into an adaptive theme for an Apple app. A single color or a palette can also be the finished result.

## From a starting color to a deliverable

1. Start with a brand color, generate a palette, extract colors from an image or map an existing asset catalog. On supported Macs a description can suggest a starting point.
2. Edit the five source colors and assign semantic roles. Locks preserve swatches during generation and move with them when reordered. Pins preserve the chosen value or platform reference for a role in one appearance.
3. Compare standard and increased-contrast appearances on Summit’s iPhone and Mac layouts. Inspect components, try a pair and review the effect of changes. Verify native colors in the destination app.
4. Save a local snapshot to revisit the work. Copy one color, add selected colors to an app as a Swift file or share the full system as a Swift package.

## Boundaries

Manual tools work without Apple Intelligence. Chroma has no accounts, analytics, third-party models, cloud library or tracking. Perceptual scales preserve the source and target OKLCH lightness steps. They do not guarantee equal perceived differences. Contrast Assistant measures opaque pairs and estimates dynamic colors on known surfaces. These results cannot certify an entire interface.

## Why these features work this way

### Prompts and examples

A mood can be easier to describe than a hex value. Examples fill the [prompt field](../Chroma/Studio/PromptBar.swift) without submitting a request. Chroma asks before replacing custom text and disables examples while a request runs.

[StudioModel](../Chroma/Studio/StudioModel.swift) captures the description at submission. Later edits leave that request unchanged. [Snapshots](../Chroma/Library/ProjectSnapshot.swift) exclude the text. The [Apple provider](../Packages/ChromaIntelligence/Sources/ChromaIntelligence/ApplePaletteProvider.swift) depends on device and language support, so manual generation remains available.

### Swift files and packages

A developer styling one button needs a fill and a readable label. The default [Swift file](Export.md) starts from the last selected swatch or inspected role. A button fill suggests its foreground. Developers can remove that suggestion, combine roles and swatches, or add every role. The preview shows what each name means in Swift and how the pair looks in the app.

A named swatch keeps one sRGB value. A role can use four different values, including native system colors. One generated file can carry both. The client adds the file to its target once and uses the names directly in SwiftUI.

Choose the advanced Swift package for teams sharing a module, scales, assets and reports. Existing package users retain their review action and `Theme` references. The [package setup](../Chroma/Studio/PackageSetup.swift) includes the steps to link the product and a copyable preview.

The second export should change the app without requiring another import. Show the target path, changed appearances and any removed or renamed references before writing. Compare the primary button and its label together. Require an explicit update and preserve any external edits. Remember destinations only by request.

### One-time exports

[Standalone SwiftUI](../Chroma/Export/SwiftSource.swift) embeds colors. Catalog references need matching assets in the target bundle. The [export sheet](../Chroma/Export/ExportSheet.swift) starts with the standalone option to make the first paste self-contained.

[CSS and JSON](../Chroma/Export/PaletteExport.swift) serve different destinations. CSS switches appearances with a media query. JSON groups them by name. Theme snippets reduce the system to five roles in light and dark mode. Use the [adaptive exports](Export.md) to keep native references and increased contrast.

### Collections and favorites

[Saved snapshots](../Chroma/Library/SavedPalette.swift) can share a name. Search lets each word match a different field on the same snapshot. A favorite narrows the results further. The [library](../Chroma/Library/LibrarySheet.swift) opens a result on Return only when exactly one matches. [Older entries](../ChromaTests/LibraryTests.swift) keep their collections and favorites.

## Open research questions

Adoption, time saved, and effects on quality remain unmeasured. Compare prompts with manual generation on the same task. Track which exports reach a project and what changes on the second export. Check how often people open the wrong snapshot as libraries grow.

Begin with the participant’s actual deliverable. Observe where they start and when they consider the task complete before suggesting a tool. Record a task outcome and the observed obstacle separately from the participant’s explanation. Use disposable examples and avoid collecting prompts, images, private project files or library contents.

- Ask what will return after save, reopen, edit and quit. [Saving is explicit](../Chroma/Library/PaletteLibrary.swift). If expectations diverge, compare an unsaved-work warning with recovery and decide what may persist before changing storage.
- Ask the participant to predict a swatch move, a generated change, a system edit and a table reset. Check whether they can locate and recover the affected role and appearance.
- Set Light action.tint to white on the sample palette. Find the affected components, distinguish estimates from exact results, review a fix and undo it. Check whether the native backgrounds remain dynamic.
- Compare Preview states and Play on a real styling problem. Record issues found only through interaction. Check whether the map, search or a smaller set of roles helps locate the fix.
- Observe whether alternate directions, quick shades, Compare Theme and custom workspace settings affect completion, visual comfort or accessibility before reducing those options.

See [architecture](Architecture.md), the [roadmap](Roadmap.md) and [release checklist](Release.md).
