# Exporting an Apple design system

Choose **Export Swift Package** (⌥⌘E) and select the folder that will contain the new package. The folder picker shows the package name and the path to `Package.swift`. The name is also the module you import in Swift. It defaults to `ChromaTheme`. Use up to 40 ASCII letters and digits, starting with an uppercase letter.

## Use the colors in Xcode

1. Choose **Show in Finder** to locate the exported folder. Add that folder as a local package in Xcode and link its product to your app target.
2. Choose **Copy Preview**, paste it into a new Swift file in that target and open the canvas. The sample uses `Theme.action.primary` and `Theme.action.onPrimary` from the Summit preview. The generated README includes the same example.
3. Use `Theme.text.primary` in SwiftUI or `NativeTheme.text.primary` in UIKit and AppKit. To revisit the setup steps, choose **Use in Xcode** from the arrow beside **Update**.

The manifest declares Swift tools 6.0, iOS and iPadOS 17, and macOS 14. Package resources are processed by Xcode. Generated colors have Any, Dark, increased contrast and Dark increased contrast variants. Native references remain dynamic. A token that combines native and custom variants uses a native provider, so always use the public API instead of reading the fallback asset directly. Fixed artwork colors are available under `Theme.scale`. They never change with appearance.

Use `./Scripts/build-design-package.sh` to exercise the exporter and compile a separate client, including the copied preview and the larger example from the package, for Mac and generic iOS with phone and tablet targeting. This build-only check never launches an app or test bundle. Verify real materials, tint handling, control states, resolution of dynamic assets, and increased contrast on the intended device before shipping.

Choose **Export Snippet** (⇧⌘E) from the arrow menu for a standalone SwiftUI file, Xcode assets, CSS or JSON. Palette exports the five source swatches. Theme exports only background, surface, primary text, accent and on-accent in standard Light and Dark. All four snippet formats omit the other 41 roles and both increased-contrast variants. System references become fixed sRGB samples for each appearance. The catalog companion uses those same assets. Choose **Export Swift Package** to preserve the full adaptive system.

The package’s `Documentation/ContrastReport.md` groups below-target custom pairs by editable role, then lists every pair, appearance, target, source, ratio and verdict. Exact values use opaque sRGB assignments. Dynamic references use the same representative estimates as **Preview** in Contrast Assistant. This keeps the report reproducible across Macs. Local AppKit estimates can differ. Estimates are design guidance and cannot certify accessibility. Materials, artwork and type scaling remain outside the report.

## Regenerating

Choose **Update** (⌥⌘E) after an edit. Chroma reports **Updated** when it writes changes and **Up to Date** when the generated files already match. A missing package stops the update. Use the arrow menu and **Export As** to pick a different destination or name.

Reopening a saved snapshot restores its module name. Chroma keeps folder access only for the session. Choose the existing package folder or its parent with the matching module name. If generated files would change, Chroma asks before updating a package chosen through the picker. It verifies ownership again before writing. Choosing a package with a different name stops the export to avoid creating a nested copy.

Keep ChromaManifest.json in source control. It records the module, stable token paths and SHA-256 checksums of generated files. Re-export verifies ownership before writing, leaves identical output untouched and preserves unrelated files. Put custom code in separate Swift files. A missing or edited generated file, symlink on an owned path, unsupported manifest or unowned collision stops export. Packages made without a manifest require a fresh destination.

Chroma stages replacement files, moves originals into a private backup, installs changed files and updates the manifest last. A failed install restores the originals. If rollback is interrupted, retain the reported backup folder, inspect its originals and restore them before retrying. Avoid concurrent external edits during export. A multi-file update does not provide crash-level atomicity.
