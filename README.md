# Chroma

Chroma is a native Mac studio for building iOS color themes. Put five swatches to work on an illustrated trail screen or a settings list, compare appearances, and export the exact colors you chose.

## Design a theme

Choose **Brand** (⌘B) to build from one hex or a sampled color. Select a family to copy its 50–950 tones. Apply Brand replaces all swatches and clears locks in one undoable step.

1. Start with **Generate**, extract a local image or pick a color from your screen with the eyedropper. On supported Macs, Apple Intelligence can interpret a description on device.
2. Drag a swatch onto a Light or Dark cell under **Interface colors**. Or click a label, button, card or background in the iPhone preview. Choose a swatch, enter a six-digit hex value or restore the automatic color. The phone illustrates the theme with sample screens.
3. Press **⇧⌘P** to compare both modes side by side. Switch between **Explore** and **Settings** to see the same theme in different contexts. Narrow windows have an iPhone button in the toolbar.
4. Check the **AA** count. It covers primary text on the background and surface plus the label on the accent, in both appearances. Each primary text ratio shows the weaker pairing. Open a failing cell for the individual ratios and a suggested text color when available.
5. For more control, open **Contrast Lab** with **⇧⌘K**. Start from a selected swatch or either appearance. **Apply Colors** changes four roles in the destination appearance and keeps its background.

Editing or moving a swatch updates automatic colors. Explicit color assignments stay pinned through edits and Brand changes, even when they match the current default. Reset restores automatic behavior. Generate and image import start a fresh theme. Use Undo to restore the previous workspace or save a snapshot before exploring.

Select a swatch and open **Scale** to inspect its OKLCH values. Choose a shade to copy its hex without changing the palette. The source marker moves toward the ends for very light or dark colors.

Use the arrows to move the selected color. Lock a swatch to keep it during generation. Unlock at least one swatch to generate again.

## Organize and share

Save a named copy with an optional collection. The Library stores the five swatches and both appearances locally. Search by name, group, swatch hex or saved interface hex. Press Return to open a single match. Loading clears locks. Older snapshots derive their interface colors when opened. Saving a themed snapshot upgrades the library to a format older Chroma builds cannot open.

## Use a theme in Xcode

Choose **Export Design System** (⌥⌘E) to create a dependency-free Swift package with four appearances, platform colors, SwiftUI previews and developer documentation. See [package export](Documentation/Export.md).

Open **Export → Theme → Xcode assets**, choose a unique prefix and create a catalog in a folder. Add it to your app target. **Copy SwiftUI** gives you the matching named colors for the app bundle. With the default prefix, use them like this.

```swift
Text("Start hike")
    .foregroundStyle(ChromaTheme.onAccent)
    .padding()
    .background(ChromaTheme.accent, in: .capsule)
```

The separate **SwiftUI** export embeds both appearances for iOS 17+ and macOS 14+. Choose either that source or the catalog companion for the same prefix. CSS uses a dark media query and JSON uses light and dark groups. Select **Palette** for the original five swatches in any format.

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
| Copy the selected color as Hex, SwiftUI or UIColor using the copy menu selection | ⇧⌘C |
| Sample a screen color for the current swatch or open edit draft | ⇧⌘I |
| Preview both appearances together | ⇧⌘P |
| Save a named snapshot or open the library | ⌘S or ⌘L |
| Export CSS, SwiftUI, JSON tokens or a new Xcode asset catalog | ⇧⌘E |
| Extract a palette from a local image | ⌘I |
| Edit the selected hex or RGB channels | ⌘E |
| Undo or redo a palette change | ⌘Z or ⇧⌘Z |
| Check contrast and preview text, surface and accent colors | ⇧⌘K |
| Generate without AI | ⌘G |
| Submit a description | Return in the prompt field |
| Cancel a pending request | Escape |

If the prompt field is unavailable, use Generate. Check Again refreshes model readiness. Enabling Apple Intelligence, a supported language and downloaded model assets may be required. Prompts remain in memory. Relaunching resets the studio.

### Prompt controls

Use the sliders menu in the prompt bar to try an example, set the harmony or use the selected swatch as the base. You can also include a standalone hex like `#277D87` in the description. The selected-base option wins over typed hex. A locked middle swatch stays locked. Options apply to the next submission.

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

For a local ad hoc archive use `./Scripts/archive.sh`. See the [release checklist](Documentation/Release.md) for signing, privacy review and distribution.

## Repository

- `Chroma/App` composes dependencies. `Chroma/Studio` owns the window content and workflow.
- `Chroma/Library`, `Chroma/Import` and `Chroma/Export` contain the local storage and file workflows.
- `Packages/ChromaCore` contains the standalone color engine.
- `Packages/ChromaIntelligence` contains the provider contract and Apple implementation.
- `ChromaTests` covers the app. Each package owns its tests.

Read the [product brief](Documentation/Product.md), [architecture](Documentation/Architecture.md) and [roadmap](Documentation/Roadmap.md).
