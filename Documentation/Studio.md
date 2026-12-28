# Studio guide

A **swatch** is a source color. A **role** describes where a color appears, such as a button fill or label. One swatch can supply several roles. Each role can change with light mode, dark mode, and increased contrast.

[Start a palette](#start-a-palette) · [Edit colors](#edit-colors) · [Preview](#preview-your-app) · [Check contrast](#check-contrast) · [Save](#save-and-reopen-projects) · [Shortcuts](#keyboard-shortcuts)

## Start a palette

| Starting point | What to do |
| --- | --- |
| A single color | Open **Brand** (⌘B). Enter a hex value or sample the screen. Choose **Review Directions** to compare treatments. |
| An image | Press ⌘I. Review the sampled swatches and choose a brand seed. Chroma labels any extra colors it generates. |
| An existing Xcode project | [Import a color catalog](#import-a-color-catalog) with ⌥⌘I. |
| No starting color | Press ⌘G to generate a palette locally. Lock any swatches you want to keep. |
| A description | Open **Palette** (⌘E) and choose **Examples** or type a prompt. Choose **Create with AI** to submit it. |

On the Welcome screen, click an outer card to try that color as the starting point. Click the center card to copy its hex value. **Skip** opens the sample project.

### Control generation

Open **Generation Options** beside Generate to set a harmony or use the selected swatch as the base. These settings apply to the next generation, including prompts. A selected base takes priority over a hex value in the prompt. Fixing both controls repeats the same local proposal. **Reset Options** restores the rotating sequence.

**Original** puts the base in the middle of the palette. **Essential**, **Expressive**, and **Tonal** use it as the primary color unless that position is locked. Review the effects on components, contrast, and exports before choosing **Apply Direction**. Undo restores the previous project.

If prompts are unavailable, choose **Check Again** or use **Generate**. Prompts require a supported Mac and language, Apple Intelligence, and downloaded model assets. Chroma asks before replacing your draft with an example. Snapshots exclude prompt text.

### Import a color catalog

1. Choose **Import → Import Color Assets**. Select a local `.xcassets` package.
2. Review the suggested matches. For example, `ChromaSurface` maps to `surface.card`. A shorter name like `Surface` can be ambiguous.
3. Choose one source per target. Check the warnings for duplicates, unsupported variants, and contrast changes.
4. Choose **Apply Mappings**. Undo reverses the import. Chroma leaves the original catalog untouched.

Chroma reads universal, opaque sRGB colors. Only mapped appearances become pinned. Other roles can change when they depend on a mapped color. Wide gamut, transparency, hardware-specific variants, and unresolved references require review.

## Edit colors

Select a swatch in the bottom strip. Open **Scale** to copy a quick shade or one of eleven numbered tones. The marker shows where the source falls on the scale.

| To keep a color when… | Use | What stays fixed |
| --- | --- | --- |
| Generating a palette | **Lock** on a swatch | The swatch value. Its lock moves with it when you reorder colors. |
| Editing a source | **Pin selected source** or **Pin RGB** in the inspector | The role’s color in the selected appearance. |
| Using a platform color | **Pin System** where available | The reference to the system color. The platform resolves its value. |

Moving a swatch changes which family it supplies. The five positions are Primary, Secondary, Tertiary, Accent, and Complementary. If every swatch is locked, unlock one before generating again.

### Find and reset a role

Press ⌘F and search by Swift path, hex value, component name, or assignment such as “pinned”. Use the arrow keys and Return to inspect a match. Escape returns to the role map. In a narrow window, **Colors** and **Inspector** share the sidebar.

Choose an appearance before editing. Drag a swatch onto that appearance or choose **Edit**. Click the Swift path to copy it. The copy button on a system sample copies its current RGB hex.

**Reset** in an editor clears one assignment. **Reset** in the Palette table clears the five listed roles in standard Light and Dark. Other roles and increased-contrast pins stay intact.

## Preview your app

**Summit** shows the palette in a sample hiking app. Switch between **List**, **Detail**, and **Settings** on iPhone or Mac. Press ⇧⌘P to compare light and dark. The half-circle control toggles increased contrast for both.

- To inspect a color, click a component. Select a role in the map to highlight its uses. Choose a linked example to reveal a hidden state. Escape returns to the previous scene.
- To try the interface, choose **Play**. Search trails, change units, or bookmark a hike. These actions affect only the example session. Pause to inspect colors again.
- To see more of the canvas, press ⌥⌘F. Click a component while inspecting to restore the panels.

**Gallery** shows individual controls. Use **Jump to** to find a family and click a sample to inspect its colors. The [component catalog](Gallery.md) lists the roles each sample uses. Check platform colors and materials in your own app, especially for simulated iPhone layouts.

## Check contrast

1. Open **Contrast Assistant** (⇧⌘K). Start with **All roles** or choose **Selection** for the current role and appearance.
2. Expand a group to see which components share a problem. Choose **Inspect** to find one on the canvas.
3. Choose **Review Fix** for one group or **Review All Fixes** for several. Compare the colors, pins, and ratios before choosing **Apply Changes**.
4. Check for unresolved pairs. Undo reverses the whole edit.

| Result | How to read it |
| --- | --- |
| Exact | Both colors have known opaque sRGB values. |
| Preview estimate | At least one color uses a sample. The iPhone preview and exported report use these values. |
| Mac estimate | Chroma asks AppKit for colors in the selected appearance. Missing values fall back to labeled preview estimates. |
| Unavailable | The background is unknown, so Chroma gives no ratio or verdict. |

Use **Pair Lab** to try changing either side. Approving a custom value for a dynamic color pins it in that appearance. **Compare Theme** checks the selected swatch against a smaller set of examples. Neither estimates nor passing pairs establish accessibility for the whole app.

## Save and reopen projects

**Save Snapshot** (⌘S) creates a separate copy even if you reuse a name. **Edit Details** updates the existing entry. The library keeps the five inputs, locks, selection, generation options, module name, and assignments for all four appearances.

Open **Library** (⌘L) and search by name, collection, module, or hex. For example, “Travel Coast” finds “Coast” in the “Travel” collection. Each word must match the same snapshot. Press Return to open a single match. Star a snapshot to enable **Favorites**.

Older palettes and paired themes remain readable. Saving a project upgrades the library to version 3. Older versions of Chroma cannot open that library.

Saving a snapshot leaves exported files alone. See [Update a Swift file](Export.md#update-a-swift-file) to send your changes to Xcode.

## Keyboard shortcuts

| Action | Shortcut |
| --- | --- |
| Select a swatch | ⌘1 through ⌘5 |
| Quick Copy the selected color | ⇧⌘C |
| Sample a screen color in the palette editor | ⇧⌘I |
| Preview both appearances together | ⇧⌘P |
| Save a named snapshot or open the library | ⌘S or ⌘L |
| Export a snippet or Xcode asset catalog | ⇧⌘E |
| Extract a palette from a local image | ⌘I |
| Import colors from an Xcode asset catalog | ⌥⌘I |
| Open Brand | ⌘B |
| Open the palette editor or edit the selected swatch | ⌘E |
| Find a color or focus the canvas | ⌘F or ⌥⌘F |
| Use in Xcode or review file or package changes | ⌥⌘E |
| Undo or redo a palette change | ⌘Z or ⇧⌘Z |
| Check contrast and preview text, surface and accent colors | ⇧⌘K |
| Generate without AI | ⌘G |
| Submit a description | Return in the prompt field |
| Cancel a pending request | Escape |
