# Chroma

Chroma is a native Mac studio for building adaptive color systems for Apple apps. Explore colors on a live canvas and add the ones you need to your app in one Swift file.

## Your first palette

Choose a starting color, enter a six-digit hex value or use the eyedropper (⇧⌘I). Click an outer card to build a new palette from that color. The center card copies the primary hex. Click either **Start hike** preview to compare text contrast in light and dark. Click `.appActionPrimary` to copy the SwiftUI reference for the default file.

**Use This Palette** opens the same colors in Studio with Compare on. Save a snapshot (⌘S) to keep the project. **Skip** or Escape opens the sample project. Both choices dismiss the experience for future launches.

Choose **Help → Welcome to Chroma** to try another palette. **Review Theme** lets you compare it with your current work before applying any changes.

## Design a theme

Choose **Brand** (⌘B) to build from one hex or a sampled color. Select a family to copy its 50–950 tones. Choose **Review Directions** to compare treatments before changing the system.

1. Select a source in the bottom strip to edit, lock or copy its hex. Open **Palette** (⌘E) for screen sampling, reordering, prompts and the five-role editor.
2. Click a component or choose a swatch in the role map. Press ⌘F to search by Swift path, component (try “Start hike” or “display name”), platform name, hex, “generated”, “system” or “pinned” in the current appearance. Use the arrow keys to highlight a match, Return to inspect it or Escape to return to the map.
3. In narrow windows, **Colors** and **Inspector** share the sidebar. Selecting a role opens **Inspector**. Choose an appearance and use **Pin selected source**, choose a tone, drag a swatch onto an appearance or choose **Edit**. Click the Swift path to copy it. The copy button on a system sample copies only the RGB hex.
4. Use ⇧⌘P to compare light and dark. The half-circle control switches both to increased contrast. Choose **Fit**, **100%** or **125%** for Summit. Press ⌥⌘F for more space. Click a component while inspecting to bring the panels back.
5. Open **Contrast Assistant** with ⇧⌘K to find and fix low-contrast components. The contrast link in the inspector opens **Selection** for the active role and appearance.

### Edit roles

The palette editor shows five roles. Select a cell to focus its standard appearance in the inspector. Both editors show whether the color is automatic or pinned. **Pin System** keeps a dynamic reference where supported. Editing a system sample leaves it dynamic until you change the RGB value and choose **Pin RGB**.

**Reset** in an individual editor restores that appearance’s automatic assignment. **Reset** in the table header clears only the five roles’ standard Light and Dark pins. Other roles and increased-contrast pins stay intact.

### Review contrast

Start with **All roles**. The assistant groups below-target pairs by the role you can change. For example, setting Light `action.tint` to white on the sample palette creates five low-contrast checks. One **Review Fix** shows the proposed tint across all five. **Inspect** reveals the component on the canvas. **Selection** limits the view and repair to the current appearance.

- **Exact** uses two opaque sRGB assignments, including generated colors.
- **Preview estimate** uses representative colors for dynamic references. The iPhone canvas and exported Markdown use this source.
- **Mac estimate** uses AppKit colors resolved on this Mac for the requested appearance. Mac and Gallery start here. Switch sources to compare. A missing native sample falls back to a labeled preview estimate.
- **Unavailable** means the underlying surface is unknown. Chroma gives no ratio or verdict.

The sample palette has 152 checks across four appearances. In Preview, 8 are exact and 144 are estimates. Expand **Meets target** for passing custom pairs or **Platform defaults** for untouched system pairs. Optional device checklists live under **How contrast is calculated**. Estimates help design a palette and cannot certify accessibility.

**Review Fix** adjusts an editable role while preserving native references. **Review All Fixes** can change several roles. Review the before-and-after colors, ratios and pins, then choose **Apply Changes** or **Cancel**. Undo reverses the whole edit. A fix can leave conflicting pairs unresolved.

Use **Pair Lab** to try either side manually. Choosing a different color for a dynamic role creates an opaque pin in that appearance upon approval. **Compare Theme** explores the selected swatch in standard Light or Dark. The palette editor’s six sample AA checks are separate from component coverage.

### Edit sources

Editing or moving a swatch updates automatic colors. Explicit color assignments stay pinned through edits and Brand changes, even when they match the current default. Reset restores automatic behavior. Generate, prompts and image input open a review. Locks and pins carry over unless you clear their checkboxes. Use Undo to restore the previous workspace or save a snapshot before exploring.

Select a swatch and open **Scale** to inspect its OKLCH values. Switch between five quick shades and the eleven numbered tones used by brand families. Both run light to dark. Choose a shade to copy its hex without changing the palette. The source marker moves toward the ends for very light or dark colors.

The five positions supply Primary, Secondary, Tertiary, Accent and Complementary. Moving a color with the arrows swaps which families the two swatches supply. Locks move with colors. Pins stay with roles and appearances. Lock a swatch to keep it during generation. If every swatch is locked, use **Unlock** on the strip to free the selected color and generate again.

## Organize and share

Choose **Save Snapshot** (⌘S) to create a separate local copy, even when you reuse a name. Edits after opening a snapshot stay in memory until you save another one. **Edit Details** changes the existing entry. The local Library preserves the five inputs, locks, selection, generation options, package name and all four appearances with their pins. Search across names, collections, modules and hex values. For example, type “Travel Coast” to find “Coast” in the “Travel” collection. Every word must match. Return opens a single match.

Star a snapshot to enable the **Favorites** filter. Turning it off keeps your search. Older palettes and paired themes remain readable. Saving a project upgrades the library to version 3, which older Chroma builds cannot open.

## Use colors in Xcode

1. Inspect the **Start hike** button and choose **Use in Xcode** (⌥⌘E). In a narrow window, choose **Xcode**.
2. Keep **Primary** and **On primary** selected. Check the light and dark previews, then choose **Save Swift File**.
3. Include `AppColors.swift` in your app target. Choose **Copy Example** and paste it into a SwiftUI view.

```swift
Button {} label: {
    Label("Start hike", systemImage: "figure.hiking")
        .font(.headline)
        .foregroundStyle(.appActionOnPrimary)
        .padding(.horizontal, 22).padding(.vertical, 10)
        .background(.appActionPrimary, in: .capsule)
}
.buttonStyle(.plain)
```

Mix **Roles** and **Palette** in the same file. Roles adapt to light, dark and increased contrast. System colors resolve in the app. Palette swatches keep their sRGB values across appearances.

After a change, choose **Review** (⌥⌘E) and **Update File**. Select **Remember this Swift file on this Mac** when saving to reconnect across launches. Chroma never updates files automatically.

For a shared module with all 46 roles, scales, adaptive assets and reports, choose **Export Swift Package** from the arrow menu. Existing package connections keep their toolbar action. See the [Xcode guide](Documentation/Export.md) for setup and safe updates.

### Export a snippet

Choose **Make a Copy** (⇧⌘E) from the arrow menu. **Standalone SwiftUI** is selected initially. **Theme** includes 5 of 46 roles in standard Light and Dark only. It omits increased-contrast variants and replaces system references with fixed sRGB samples. Choose **Palette** for the original five swatches.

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
| Quick Copy the selected color using your preferred format or the palette editor’s override | ⇧⌘C |
| In the palette editor, sample a screen color for the current swatch or open edit draft | ⇧⌘I |
| Preview both appearances together | ⇧⌘P |
| Save a named snapshot or open the library | ⌘S or ⌘L |
| Export a snippet or Xcode asset catalog | ⇧⌘E |
| Extract a palette from a local image | ⌘I |
| Import colors from an Xcode asset catalog | ⌥⌘I |
| Open the palette editor, then edit the selected swatch | ⌘E |
| Find a color or focus the canvas | ⌘F or ⌥⌘F |
| Use in Xcode or review file or package changes | ⌥⌘E |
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

Scripts locate the root from their own paths. The same full check can run on a macOS CI runner with Xcode selected and a GUI session for the hosted app tests. No model access is needed. See [AGENTS.md](AGENTS.md#validation) for how agents select and run checks.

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

The role map keeps all 46 roles in ten groups. A dot beneath a swatch means that role is visible in the current scene. Hover a swatch to outline its uses, then click to select it. Click an element in Summit to select the matching swatch and appearance. Try the fill and label of **Start hike** separately. Brand colors can also outline the actions they supply. Pinned actions stop following the brand.

Choose an example in the inspector to reveal another screen, a Mac-only control or a hidden state. Try **Status → Error → Glacier Pass** and then **Action → Destructive → Swipe to remove bookmark**. Escape returns to your previous scene. Space toggles highlights or opens an example. The inspector enlarges card edges and separators. For the 21 roles without a direct Summit placement, the inspector shows a small example in the selected appearance. These examples do not count as screen usage or additional contrast checks.

Use **List**, **Detail** and **Settings** to try one system on iPhone or Mac. Open **Preview states** to see a closed trail, swipe action, empty field, enabled preferences or Mac selection. Escape restores the original scene. Choose **Play** beside the screen picker to search trails, swipe a phone row left or open its context menu, save a route, change units and adjust preferences. These interactions affect only the example app. Pause to inspect a component. The landscape and thumbnails stay the same across all palettes and appearances.

The iPhone illustration uses representative system swatches. The desktop canvas resolves AppKit references in a matching appearance. Layouts are rendered locally in SwiftUI. Check real materials, device settings and accessibility behavior in the destination app.

## Explore the Semantic Color Gallery

Choose **Gallery** beside **Summit**. Scroll through the [component catalog](Documentation/Gallery.md) or use **Jump to** for a section. Choose **UIKit button configurations** to compare seven states for each button style. **Native SwiftUI styles · macOS** shows forms, menus, SF Symbols and control groups. Choose **In context** to see Account settings, Delete confirmation and Sync status together. Use **Compare** to see light and dark side by side. Turn on increased contrast to compare the two high-contrast appearances.

Hover or focus a role swatch to outline matching elements. Click a label, fill, border or separator to inspect its role and appearance. Choose **Show in Gallery** to jump to the first example that uses the role. Press Escape to clear inspection or **Focus Canvas** (⌥⌘F) for more room.

The native SwiftUI samples show how macOS applies the action tint. Click a sample to inspect that input. Other examples use custom drawings, including simulated UIKit controls. The states are visual references. Clicking them inspects colors without performing the depicted action.

## Customize the workspace

Open **Chroma → Settings** (⌘,). Chroma remembers the last pane. **Restore Defaults** changes only that pane. [See every default and when it takes effect](Documentation/Settings.md).

- **General** follows macOS by default. Choose Light or Dark independently of your previews, sort snapshots within collections and check Apple Intelligence availability.
- **Workspace** controls the backdrop, glow and grid. **Neutral workspace** temporarily hides all three. Choose Solid, Frosted, Glass or Clear. Background visibility and wallpaper lighting adjust the desktop behind Chroma without changing your wallpaper. Reduce Transparency forces Solid.
- **Previews** sets the starting canvas, Summit device and screen, preview appearance, comparison and contrast for the next launch. Gallery card width changes immediately.
- **Copy & Export** previews the exact text for ⇧⌘C. Choose Hex, SwiftUI or UIColor. Set the content, format and filename prefix for new snippets. Individual exports can still override these choices.

Preferences stay on this Mac. They leave saved palettes, color assignments and Swift package settings alone.

## Compare creative directions

Start with Brand (⌘B), Generate (⌘G), a local image (⌘I) or a prompt in the palette editor (⌘E). For an image, pick a sampled swatch as the brand seed. Essential balances the companion colors, Expressive increases separation and saturation, and Tonal softens the companions. Original keeps the extracted or generated palette order when available.

Review shows the current and proposed palettes together. Expand **Compare directions** to see the alternatives. Each direction shows the resulting five source colors, with a lock on every preserved swatch. Turning off **Keep locked swatches** updates all the choices. Review the exact result, affected components, four-appearance changes, failures and runtime checks. The proposed colors stay separate until **Apply Direction**. Undo restores the previous system. The selected treatment is saved with the project. The raw description and image are never saved.

## Import Xcode colors

Choose **Import → Import Color Assets** (⌥⌘I) and select a local .xcassets package. Review suggested destinations, repeated values, missing appearances and unsupported sets. Rows distinguish normalized token names, Chroma snippet names and possible aliases. For example, ChromaSurface maps to surface.card, while Surface suggests surface.primary as an alias. Filter by token or asset name. Choose one asset per token or skip it. **Changes** shows downstream effects. Check the resulting contrast before **Apply Mappings**. Undo reverses the entire import. The original catalog stays untouched.

Only explicitly listed variants become pinned. Any maps to Light. Omitted slots retain their existing assignments. For a Theme snippet with the default prefix, Chroma suggests the original five roles, including `surface.card` for `ChromaSurface`. Chroma reads opaque universal sRGB. Wide gamut, alpha, named references and hardware-specific variants are flagged for manual review. A Chroma package’s native-only colors do not appear as assets. Reopen a saved project to recover generator inputs, pins and automatic relationships.
