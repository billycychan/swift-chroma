# Chroma

**Color, in your own words.** Chroma is a native macOS palette studio. Start with five swatches, select any color to inspect its sRGB bytes, and copy its hex value. Generate cycles through a repeatable set of palettes. On supported Macs, Apple Intelligence can interpret a description on device.

Select a swatch and open **Scale** to inspect its OKLCH values. Choose a shade to copy its hex without changing the palette. The source marker moves toward the ends for very light or dark colors.

Use the arrows to move the selected color. Lock a swatch to keep it during generation. Unlock at least one swatch to generate again.

## Run locally

Use macOS 26 or later and full Xcode with a macOS 26+ SDK and Swift 6.2+ toolchain. Development builds use local ad hoc signing. No external package, API key, signing team or network service is required.

Open `Chroma.xcodeproj`, select the shared **Chroma** scheme and run on **My Mac**. Alternatively, run these commands from the repository root.

```sh
./Scripts/build.sh
open .build/Xcode/Build/Products/Debug/Chroma.app
```

| Action | Shortcut |
| --- | --- |
| Select a swatch | ⌘1 through ⌘5 |
| Copy the selected hex value | ⇧⌘C |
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

## Repository

- `Chroma/App` composes dependencies. `Chroma/Studio` owns the window content and workflow.
- `Packages/ChromaCore` contains the standalone color engine.
- `Packages/ChromaIntelligence` contains the provider contract and Apple implementation.
- `ChromaTests` covers the app. Each package owns its tests.

Read the [product brief](Documentation/Product.md), [architecture](Documentation/Architecture.md) and [roadmap](Documentation/Roadmap.md).

### Prompt controls

Use the sliders menu in the prompt bar to try an example, set the harmony or use the selected swatch as the base. You can also include a standalone hex like `#277D87` in the description. The selected-base option wins over typed hex. A locked middle swatch stays locked. Options apply to the next submission.
