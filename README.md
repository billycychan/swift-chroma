# Chroma

Chroma is a native Mac studio for building adaptive color systems for Apple apps. Explore colors on a live canvas and export a self-contained Swift package.

## Design a theme

Choose **Brand** (⌘B) to build from one hex or a sampled color. Select a family to copy its 50–950 tones. Choose **Review Directions** to compare treatments before changing the system.

1. Open the palette controls (⌘E) to edit, sample, lock or move swatches and use on-device prompts. Drag a swatch from the strip directly onto an appearance in the inspector.
2. Click a component, browse **Colors**, or press ⌘F to search by Swift path, component (try “Start hike” or “display name”), platform name, hex, “system” or “pinned” in the current appearance. Search opens separately so all 46 roles keep their places. In narrow windows click the color readout below the map to open the inspector. ⌥⌘F hides the panels. Click a component to bring them back.
3. Select an appearance, then choose a tone or **Edit**. Click a Swift path to copy it.
4. Use ⇧⌘P to compare light and dark. The half-circle control switches both to increased contrast.
5. Open **Contrast report** with ⇧⌘K to inspect failures, compare adjustments or review automatic fixes.

### Edit roles

The palette editor shows five roles. Select a cell to focus its standard appearance in the inspector. Both editors show whether the color is automatic or pinned. **Pin System** keeps a dynamic reference where supported. Editing a system sample leaves it dynamic until you change the RGB value and choose **Pin RGB**.

**Reset** in an individual editor restores that appearance’s automatic assignment. **Reset** in the table header clears only the five roles’ standard Light and Dark pins. Other roles and increased-contrast pins stay intact.

### Review contrast

Open **Pair Lab** on a row to try its exact pair and appearance. It compares the unrounded sample ratio with that row’s target and shows AA and AAA text thresholds. System samples still need device verification.

**Compare Theme** starts from the selected swatch and can change text, surface, accent and its label in standard Light or Dark. Both tools show a review before applying changes as one undoable edit.

**Contrast coverage** counts each role pair once per appearance. With no overrides, Chroma measures 8 of 152 checks. The other 144 involve system colors and need verification on device. Choose **Verify** to copy a checklist of unresolved pairs and contrast targets for each appearance. The overall counts stay visible when you filter the report. The palette editor’s six sample AA checks use illustrative colors and are separate from this total.

### Edit sources

Editing or moving a swatch updates automatic colors. Explicit color assignments stay pinned through edits and Brand changes, even when they match the current default. Reset restores automatic behavior. Generate, prompts and image input open a review. Locks and pins carry over unless you clear their checkboxes. Use Undo to restore the previous workspace or save a snapshot before exploring.

Select a swatch and open **Scale** to inspect its OKLCH values. Switch between five quick shades and the eleven numbered tones used by brand families. Both run light to dark. Choose a shade to copy its hex without changing the palette. The source marker moves toward the ends for very light or dark colors.

The five positions supply Primary, Secondary, Tertiary, Accent and Complementary. Moving a color with the arrows swaps which families the two swatches supply. Locks move with colors. Pins stay with roles and appearances. Lock a swatch to keep it during generation. Unlock at least one swatch to generate again.

## Organize and share

Choose **Save Snapshot** (⌘S) to create a separate local copy, even when you reuse a name. Edits after opening a snapshot stay in memory until you save another one. **Edit Details** changes the existing entry. The local Library preserves the five inputs, locks, selection, generation options, package name and all four appearances with their pins. Search across names, collections, modules and hex values. For example, type “Travel Coast” to find “Coast” in the “Travel” collection. Every word must match. Return opens a single match.

Star a snapshot to enable the **Favorites** filter. Turning it off keeps your search. Older palettes and paired themes remain readable. Saving a project upgrades the library to version 3, which older Chroma builds cannot open.

## Use a theme in Xcode

1. Choose **Export Swift Package** (⌥⌘E). In a narrow window, choose **Export**. Keep `ChromaTheme` or name your package, then select the folder where it should live.
2. In Xcode, add the generated folder as a local package and link its product to your app target. **Show in Finder** reveals the folder.
3. Choose **Copy Preview** and paste into a new Swift file in your app. Open the canvas to see **Start hike** in your colors.

After an edit, use **Update** (⌥⌘E) to refresh the same package. The arrow beside it offers **Use in Xcode**, **Show in Finder** and **Export As**. The [dependency-free package](Documentation/Export.md) preserves all 46 roles, four appearances and dynamic system colors.

### Export a snippet

Choose **Export Snippet** (⇧⌘E) from the arrow menu. **Standalone SwiftUI** is selected initially. **Theme** includes 5 of 46 roles in standard Light and Dark only. It omits increased-contrast variants and replaces system references with fixed sRGB samples. Choose **Palette** for the original five swatches.

For a catalog, select **Theme** and **Xcode assets**, choose a unique prefix and create a catalog in a folder. Add it to your app target. **Copy Asset References** copies SwiftUI code that requires those named colors in the app bundle. With the default prefix, use them like this.

```swift
Text("Start hike")
    .foregroundStyle(ChromaTheme.onAccent)
    .padding()
    .background(ChromaTheme.accent, in: .capsule)
```

Choose **Standalone SwiftUI** for embedded colors without a catalog. Theme output adapts on iOS 17+ and macOS 14+. Use one SwiftUI source per prefix because both declare the same type.

**Copy CSS** gives you custom properties with dark mode overrides. **Copy JSON** gives you color tokens grouped by appearance. For either format or Standalone SwiftUI, the copied text matches the file.

## Run locally

Chroma targets macOS 26 or later. Build with Xcode 27 and Swift 6.4 or later for the SwiftUI content builders. Development builds use local ad hoc signing. No external package, API key, signing team or network service is required.

Open `Chroma.xcodeproj`, select the shared **Chroma** scheme and run on **My Mac**. Alternatively, run these commands from the repository root.

```sh
./Scripts/build.sh
open .build/Xcode/Build/Products/Debug/Chroma.app
```

| Action | Shortcut |
| --- | --- |
| Select a swatch | ⌘1 through ⌘5 |
| In the palette editor, copy the selected color as Hex, SwiftUI or UIColor using the copy menu selection | ⇧⌘C |
| In the palette editor, sample a screen color for the current swatch or open edit draft | ⇧⌘I |
| Preview both appearances together | ⇧⌘P |
| Save a named snapshot or open the library | ⌘S or ⌘L |
| Export a snippet or Xcode asset catalog | ⇧⌘E |
| Extract a palette from a local image | ⌘I |
| Import colors from an Xcode asset catalog | ⌥⌘I |
| Open the palette editor, then edit the selected swatch | ⌘E |
| Find a color or focus the canvas | ⌘F or ⌥⌘F |
| Export or update the Swift package | ⌥⌘E |
| Undo or redo a palette change | ⌘Z or ⇧⌘Z |
| Check contrast and preview text, surface and accent colors | ⇧⌘K |
| Generate without AI | ⌘G |
| Submit a description | Return in the prompt field |
| Cancel a pending request | Escape |

If the prompt field is unavailable, use Generate. Check Again refreshes model readiness. Enabling Apple Intelligence, a supported language and downloaded model assets may be required. Prompts remain in memory. Relaunching resets the studio.

### Prompt controls

Choose **Generation Options** beside Generate in the palette editor. Harmony and selected-base choices work for both local Generate and prompts, including local generation on Macs without Apple Intelligence. With both fixed, Generate repeats the same proposal. Reset Options restores the rotating sequence.

When prompts are available, choose **Examples** beside the description field to fill it without starting a request. Chroma asks before replacing your own text. Choose **Create with AI** or press Return to submit.

You can also include a standalone hex like `#277D87` in the description. The selected-base option wins over typed hex. The Original option uses the five-swatch harmony with a middle base. The three design directions use that base as the primary unless its slot is locked. Options apply to the next submission.

## Validate

| Command | Scope |
| --- | --- |
| `./Scripts/build.sh` | Build the Debug app |
| `./Scripts/check.sh --build-only` | Lint and compile the app, packages and test targets without executing tests |
| `./Scripts/test.sh core` | Run deterministic color tests |
| `./Scripts/test.sh intelligence` | Run adapter mapping and availability tests |
| `./Scripts/test.sh app` | Run studio orchestration tests |
| `./Scripts/check.sh` | Lint, build and run all three suites |

Scripts locate the root from their own paths. The same full check can run on a future macOS CI runner with Xcode selected and a GUI session for the hosted app tests. No model access is needed. Agents must follow the [approval rules](AGENTS.md) before any test run.

### Optional Codex workflow: pstack

Run `./Scripts/setup-pstack.sh` to download pstack with `gh` and copy its skills into this repository’s `.agents/skills/` directory. Pass an absolute path to a local pstack checkout to install from that checkout. The script preserves identical installations and stops if an existing skill differs.

Invoke `$poteto-mode` for substantial work. Chroma uses `gpt-6.2-sol` with high reasoning for delegated pstack roles. Use `$setup-pstack` in this repository to update [Chroma’s model settings](.agents/pstack-models.md). The [project workflow rules](AGENTS.md#pstack-workflow-optional) apply to delegation and verification.

For a local ad hoc archive use `./Scripts/archive.sh`. See the [release checklist](Documentation/Release.md) for signing, privacy review and distribution.

## Repository

- `Chroma/App` composes dependencies. `Chroma/Studio` owns the window content and workflow.
- `Chroma/Library`, `Chroma/Import` and `Chroma/Export` contain the local storage and file workflows.
- `Packages/ChromaCore` contains the standalone color engine.
- `Packages/ChromaIntelligence` contains the provider contract and Apple implementation.
- `ChromaTests` covers the app. Each package owns its tests.

Read the [product brief](Documentation/Product.md), [architecture](Documentation/Architecture.md) and [roadmap](Documentation/Roadmap.md).

## Explore Summit

The **Colors** map keeps all 46 roles in ten groups. A dot beneath a swatch means that role is visible in the current scene. Hover a swatch to outline its uses, then click to select it. Click an element in Summit to select the matching swatch and appearance. Try the fill and label of **Start hike** separately. Brand colors can also outline the actions they supply. Pinned actions stop following the brand.

Choose an example in the inspector to reveal another screen, a Mac-only control or a hidden state. Try **Status → Error → Glacier Pass** and then **Action → Destructive → Swipe to remove bookmark**. Escape returns to your previous scene. Space toggles highlights or opens an example. The inspector enlarges card edges and separators. For the 21 roles without a direct Summit placement, the inspector shows a small example in the selected appearance. These examples do not count as screen usage or additional contrast checks.

Use **List**, **Detail** and **Settings** to try one system on iPhone or Mac. Open **Preview states** to see a closed trail, swipe action, empty field, enabled preferences or Mac selection. Escape restores the original scene. Choose **Play** there to search trails, swipe a phone row left or open its context menu, save a route, change units and adjust preferences. These interactions affect only the example app. Pause to inspect a component. The landscape and thumbnails stay the same across all palettes and appearances.

The iPhone illustration uses representative system swatches. The desktop canvas resolves AppKit references in a matching appearance. Layouts are rendered locally in SwiftUI. Check real materials, device settings and accessibility behavior in the destination app.

## Explore the Semantic Color Gallery

Choose **Gallery** beside **Summit** and select **Account settings**, **Delete confirmation** or **Sync status**. The three scenarios show all 46 roles in context, including focus and selection in a form, actions in a dialog, and brand and status colors in an activity panel. Use the appearance controls or **Compare** to see the same scenario in light and dark, with or without increased contrast.

Hover or focus a swatch in **Colors** to outline matching elements and reveal the role label. Click an element to select its role and appearance. Choose **Show in Gallery** in the inspector to find a role in the current scenario or open one that uses it. Clear inspection with Escape. Use **Focus Canvas** (⌥⌘F) for more room.

## Customize the workspace

Open **Chroma → Settings** (⌘,). **Neutral workspace** uses a solid background without glow or grid. Turn it off to restore your preferences. Choose **Solid**, **Frosted**, **Glass** or **Clear**. Background visibility controls how much of the desktop or windows behind Chroma shows through. Wallpaper lighting darkens or brightens that backdrop inside Chroma. Adjust the palette glow or turn off the canvas grid independently. **Reset** restores Frosted and the default lighting. macOS Reduce Transparency uses a solid workspace.

These preferences stay on this Mac and never change the wallpaper, Summit colors, saved themes or exports.

## Compare creative directions

Start with Brand (⌘B), Generate (⌘G), a local image (⌘I) or a prompt in the palette editor (⌘E). For an image, pick a sampled swatch as the brand seed. Essential balances the companion colors, Expressive increases separation and saturation, and Tonal softens the companions. Original keeps the extracted or generated palette order when available.

Review starts with a single result. Expand **Compare directions** to see the alternatives. Each direction shows the resulting five source colors, with a lock on every preserved swatch. Turning off **Keep locked swatches** updates all the choices. Review the exact result, affected components, four-appearance changes, failures and runtime checks. The proposed colors stay separate until **Apply Direction**. Undo restores the previous system. The selected treatment is saved with the project. The raw description and image are never saved.

## Import Xcode colors

Choose **Import → Import Color Assets** (⌥⌘I) and select a local .xcassets package. Review suggested destinations, repeated values, missing appearances and unsupported sets. Rows distinguish normalized token names, Chroma snippet names and possible aliases. For example, ChromaSurface maps to surface.card, while Surface suggests surface.primary as an alias. Filter by token or asset name. Choose one asset per token or skip it. **Changes** shows downstream effects. Check the resulting contrast before **Apply Mappings**. Undo reverses the entire import. The original catalog stays untouched.

Only explicitly listed variants become pinned. Any maps to Light. Omitted slots retain their existing assignments. For a Theme snippet with the default prefix, Chroma suggests the original five roles, including `surface.card` for `ChromaSurface`. Chroma reads opaque universal sRGB. Wide gamut, alpha, named references and hardware-specific variants are flagged for manual review. A Chroma package’s native-only colors do not appear as assets. Reopen a saved project to recover generator inputs, pins and automatic relationships.
