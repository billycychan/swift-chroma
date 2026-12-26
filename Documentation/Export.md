# Exporting an Apple design system

Use **Export Design System** (⌥⌘E) and pick a Swift module name and a destination folder. Add the generated folder as a local package in Xcode. Link its product to your target. The public API includes `Theme.text.primary` for SwiftUI and `NativeTheme.text.primary` for UIKit and AppKit. The generated README explains integration, platform support and how to open the supplied Xcode previews.

The manifest declares Swift tools 6.0, iOS and iPadOS 17, and macOS 14. Package resources are processed by Xcode. Generated colors have Any, Dark, increased contrast and Dark increased contrast variants. Native references remain dynamic. A token that combines native and custom variants uses a native provider, so always use the public API instead of reading the fallback asset directly. Fixed artwork colors are available under `Theme.scale`. They never change with appearance.

Use `./Scripts/build-design-package.sh` to exercise the exporter and compile a separate client, including the generated preview, for Mac and generic iOS with phone and tablet targeting. This build-only check never launches an app or test bundle. Verify real materials, tint handling, control states, resolution of dynamic assets, and increased contrast on the intended device before shipping.

The earlier snippets and individual catalog exports remain under Export Snippet (⇧⌘E). They carry either the five source swatches or the five-role light/dark sample. System references there are flattened illustrations.

The exported contrast table includes each component relationship, appearance, minimum threshold, measured ratio and verdict. “Verify on device” means a dynamic system reference is involved. The report excludes illustration pixels, translucent composites, material backgrounds and type scaling.
