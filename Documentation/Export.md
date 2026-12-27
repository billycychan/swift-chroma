# Exporting an Apple design system

The export sheet starts with the output scope. Switch between **Design System**, **Theme** and **Palette** before choosing a destination. Only Design System writes a Swift package.

Use **Export Design System** (⌥⌘E) and pick a Swift module name and a destination folder. Add the generated folder as a local package in Xcode. Link its product to your target. The public API includes `Theme.text.primary` for SwiftUI and `NativeTheme.text.primary` for UIKit and AppKit. The generated README explains integration, platform support and how to open the supplied Xcode previews.

The manifest declares Swift tools 6.0, iOS and iPadOS 17, and macOS 14. Package resources are processed by Xcode. Generated colors have Any, Dark, increased contrast and Dark increased contrast variants. Native references remain dynamic. A token that combines native and custom variants uses a native provider, so always use the public API instead of reading the fallback asset directly. Fixed artwork colors are available under `Theme.scale`. They never change with appearance.

Use `./Scripts/build-design-package.sh` to exercise the exporter and compile a separate client, including the generated preview, for Mac and generic iOS with phone and tablet targeting. This build-only check never launches an app or test bundle. Verify real materials, tint handling, control states, resolution of dynamic assets, and increased contrast on the intended device before shipping.

The earlier snippets and individual catalog exports remain under Export Snippet (⇧⌘E). Palette exports the five source swatches. Theme exports only background, surface, primary text, accent and on-accent in standard Light and Dark. All four snippet formats omit the other 41 roles and both increased-contrast variants. System references become fixed sRGB samples for each appearance. The catalog companion uses those same assets. Choose Export Design System to preserve the full adaptive system.

The exported report summarizes measured checks, passes, failures and checks requiring device verification across all appearances. Only measured checks can pass or fail. Zero failures can still leave checks to verify.

The exported contrast table includes each component relationship, appearance, minimum threshold, measured ratio and verdict. “Verify on device” means a dynamic system reference is involved. The report excludes illustration pixels, translucent composites, material backgrounds and type scaling.

## Regenerating

Choose the destination parent once. The toolbar then updates that package in one click for this session. Right-click the button for **Export As**. Reopening a project keeps its module name and asks for the parent folder again, so Chroma never stores a permanent folder grant.

Keep ChromaManifest.json in source control. It records the module, stable token paths and SHA-256 checksums of generated files. Re-export verifies ownership before writing, leaves identical output untouched and preserves unrelated files. Put custom code in separate Swift files. A missing or edited generated file, symlink on an owned path, unsupported manifest or unowned collision stops export. Packages made without a manifest require a fresh destination.

Chroma stages replacement files, moves originals into a private backup, installs changed files and updates the manifest last. A failed install restores the originals. If rollback is interrupted, retain the reported backup folder, inspect its originals and restore them before retrying. Avoid concurrent external edits during export. A multi-file update does not provide crash-level atomicity.
