# Chroma

Chroma is a local Mac studio for turning colors into an adaptive theme for an Apple app. A single color or a palette can also be the finished result.

## From a starting color to a deliverable

1. Start with a brand color, generate a palette, extract colors from an image or map an existing asset catalog. On supported Macs a description can suggest a starting point.
2. Edit the five source colors and assign semantic roles. Locks preserve swatches during generation and move with them when reordered. Pins preserve the chosen value or platform reference for a role in one appearance.
3. Compare standard and increased-contrast appearances on Summit’s iPhone and Mac layouts. Inspect components, try a pair and review the effect of changes. Verify native colors in the destination app.
4. Save a local snapshot to revisit the work. Copy one color, add selected colors to an app as a Swift file or share the full system as a Swift package.

## Boundaries

Manual tools work without Apple Intelligence. Chroma has no accounts, analytics, third-party models, cloud library or tracking. Perceptual scales preserve the source and target OKLCH lightness steps. They do not guarantee equal perceived differences. Contrast Assistant measures opaque pairs and estimates dynamic colors on known surfaces. These results cannot certify an entire interface.

## Feature decisions

Keep prompts and examples, all existing snippet formats, and optional library organization available. The product decision is to simplify each workflow. Adoption, time saved and effects on quality remain unmeasured.

## First Principles Analysis — AI prompts and examples

### 0. Should it exist?

Removing prompts leaves manual generation intact but loses the ability to describe a mood. Removing examples loses editable starting points. Keep both optional.

### 1. The real problem

Someone with a design idea may have no starting hex or harmony. They need to try a description without losing a draft or committing to the result.

### 2. Assumptions challenged

A sample description may help someone get started. That does not mean selecting one grants permission to discard their writing or submit a request. Whether prompts improve finished palettes is unknown.

### 3. Ground truths

- **Technical limit.** The [Apple provider](../Packages/ChromaIntelligence/Sources/ChromaIntelligence/ApplePaletteProvider.swift) depends on device and language availability.
- **Implementation.** [StudioModel](../Chroma/Studio/StudioModel.swift) captures the prompt at submission. Editing the field cannot change a pending request.
- **Privacy constraint.** [Project snapshots](../Chroma/Library/ProjectSnapshot.swift) exclude descriptions. Losing the text cannot be remedied by reopening a saved project.

### 4. Solution reasoned upward

Keep examples beside the [prompt field](../Chroma/Studio/PromptBar.swift). Allow switching among examples, ask before replacing custom text and wait for explicit submission. Disable example selection during generation. Harmony and base remain independent controls.

### 5. Conclusion

Protect the draft at the cost of one confirmation when switching away from custom text. Compare equivalent briefs using Brand, Generate, image and prompt in varied order. Record corrections, time to an accepted result and choices retained at export. Include Macs without Apple Intelligence.

## Choosing an Xcode destination

A developer styling one button needs a fill and a readable label. The default [Swift file](Export.md) starts from the last selected swatch or inspected role. A button fill suggests its foreground. Developers can remove that suggestion, combine roles and swatches, or add every role. The preview shows what each name means in Swift and how the pair looks in the app.

A named swatch keeps one sRGB value. A role can use four different values, including native system colors. One generated file can carry both. The client adds the file to its target once and uses the names directly in SwiftUI.

Choose the advanced Swift package for teams sharing a module, scales, assets and reports. Existing package users retain their review action and `Theme` references. The [package setup](../Chroma/Studio/PackageSetup.swift) includes the steps to link the product and a copyable preview.

The second export should change the app without requiring another import. Show the target path, changed appearances and any removed or renamed references before writing. Compare the primary button and its label together. Require an explicit update and preserve any external edits. Remember destinations only by request.

## First Principles Analysis — Snippet formats

### 0. Should it exist?

A package alone would remove direct output for stylesheets, token files and SwiftUI projects that embed colors. Keep each destination available.

### 1. The real problem

A developer needs an artifact that works in the destination project. They should know whether the copied code needs accompanying files.

### 2. Assumptions challenged

Two SwiftUI outputs can expose the same names and still require different files. The number of formats implemented tells us nothing about how often each is used.

### 3. Ground truths

- **Technical limit.** [Catalog references](../Chroma/Export/SwiftSource.swift) need matching assets in the app bundle. Standalone SwiftUI embeds color values.
- **Implementation.** [CSS and JSON](../Chroma/Export/PaletteExport.swift) encode appearance variants differently. CSS uses a media query and JSON uses named groups.
- **Compatibility constraint.** The [package](Export.md) preserves all roles and native references. Theme snippets flatten five roles to Light and Dark samples.

### 4. Solution reasoned upward

Keep the [scope and format picker](../Chroma/Export/ExportSheet.swift) in the snippet sheet. Start with Standalone SwiftUI. Name each copy action after its output. Show the asset dependency before copying and use the same text for preview and clipboard in the other formats.

### 5. Conclusion

Keep existing file formats and accept the cost of maintaining their renderers. Observe integration and a second export after an edit. Record which files actually enter the destination project and where reduced scope causes rework.

## First Principles Analysis — Collections and favorites

### 0. Should it exist?

Snapshots survive without grouping, but removing organization would hide saved group membership and the ability to retrieve a marked subset. Retain both as optional metadata.

### 1. The real problem

People need to reopen the intended snapshot even when names are similar. A collection, a color and a star can distinguish otherwise similar results.

### 2. Assumptions challenged

A single search phrase need not occur in one field. An empty collection heading or a filter with no favorites adds a choice without helping distinguish entries. The library size at which organization saves time is unknown.

### 3. Ground truths

- **Implementation.** [SavedPalette](../Chroma/Library/SavedPalette.swift) stores names, colors, collections and favorite status separately.
- **Compatibility constraint.** [Legacy entries](../ChromaTests/LibraryTests.swift) also carry collection names and favorites.
- **Technical limit.** The [library](../Chroma/Library/LibrarySheet.swift) opens a result on Return only when exactly one snapshot matches.

### 4. Solution reasoned upward

Let each search word match a different field on the same snapshot and intersect the results with Favorites. Show the filter once a star exists and keep it available while active. Omit a lone Unfiled heading.

### 5. Conclusion

Keep one search field and the existing storage format. Words may match in any order, so a phrase can return more results. Compare retrieval time and wrong opens across library sizes with and without the organization features.

## Next observations

Begin with the participant’s actual deliverable. Observe where they start and when they consider the task complete before suggesting a tool. Record a task outcome and the observed obstacle separately from the participant’s explanation. Use disposable examples and avoid collecting prompts, images, private project files or library contents.

- Ask what will return after save, reopen, edit and quit. [Saving is explicit](../Chroma/Library/PaletteLibrary.swift). If expectations diverge, compare an unsaved-work warning with recovery and decide what may persist before changing storage.
- Ask the participant to predict a swatch move, a generated change, a system edit and a table reset. Check whether they can locate and recover the affected role and appearance.
- Set Light action.tint to white on the sample palette. Find the affected components, distinguish estimates from exact results, review a fix and undo it. Check whether the native backgrounds remain dynamic.
- Compare Preview states and Play on a real styling problem. Record issues found only through interaction. Check whether the map, search or a smaller set of roles helps locate the fix.
- Observe whether alternate directions, quick shades, Compare Theme and custom workspace settings affect completion, visual comfort or accessibility before reducing those options.

See [architecture](Architecture.md), the [roadmap](Roadmap.md) and [release checklist](Release.md).
