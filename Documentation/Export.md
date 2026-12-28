# Use Chroma colors in Xcode

Choose a [Swift file](#add-a-swift-file-to-one-app) for selected colors or a [Swift package](#share-the-complete-system-as-a-swift-package) for a shared module. Both preserve native system colors and increased contrast. For CSS, JSON, or a smaller static export, [make a one-time copy](#make-a-one-time-copy).

## Add a Swift file to one app

1. Select a swatch or inspect a component. Choose **Use in Xcode** (⌥⌘E). If the toolbar already shows **Review**, choose **New Swift File** from the arrow menu.
2. Search **Roles** and **Palette**. Your selection carries across tabs. Selecting a button fill or selection background also selects its foreground. Remove the foreground if you supply your own. **All Roles** selects all 46 roles. **Clear All** clears both tabs.
3. Keep the prefix `App` or enter up to 32 ASCII letters and digits starting with an uppercase letter. The prefix determines the Swift names. Use a distinct prefix for each generated file in the same target.
4. Compare the colors or switch to **Swift** to inspect the source. Choose **Save Swift File**. For a one-time paste, choose **Copy Swift** instead.
5. Use **Show in Finder** to locate the saved file. Include it in your Xcode target. Choose **Copy Example** and paste it into a SwiftUI view. For updates to reach Xcode, reference the same file you saved in Chroma.

With the default prefix, use `.tint(.appActionPrimary)` for the primary action or `.foregroundStyle(.appSourcePrimary)` for the fixed primary swatch. In UIKit or AppKit, use `AppColors.actionPrimary` or `AppColors.sourcePrimary`. Roles preserve Light, Dark and both increased-contrast variants, including platform references. Swatches track the named palette slot and stay fixed across appearances.

## Update a Swift file

Choose **Review** and check the changes since the last export. Use **Edit Selection** to change the included colors. You can also choose **Add to Swift File** in the inspector or **Use in Xcode** on a swatch. Changing the prefix or removing a color can require edits to your Swift code.

Choose **Update File** and rebuild the app. Chroma checks the file against the last export before replacing it. If you edited it elsewhere, use **Save As** with a new name and compare the two versions. Keep custom extensions in separate files.

By default the connection lasts for the session. Select **Remember this Swift file on this Mac** when saving to store the permission, selection and last exported values locally. Save a new snapshot to retain the link or use **Remembered Files** from the arrow menu. **Forget Swift File** removes the local link for all snapshots and leaves the file intact.

## Share the complete system as a Swift package

Choose **Export Swift Package** from the arrow beside the toolbar action and select the folder that will contain the new package. The folder picker shows the package name and the path to `Package.swift`. The name is also the module you import in Swift. It defaults to `ChromaTheme`. Use up to 40 ASCII letters and digits, starting with an uppercase letter.

### Link the package in Xcode

1. Choose **Show in Finder** to locate the exported folder. Add that folder as a local package in Xcode and link its product to your app target.
2. Choose **Copy Preview**, paste it into a new Swift file in that target and open the canvas. The sample uses `Theme.action.primary` and `Theme.action.onPrimary` from the Summit preview. The generated README includes the same example.
3. Use `Theme.text.primary` in SwiftUI or `NativeTheme.text.primary` in UIKit and AppKit. To revisit the setup steps, choose **Xcode Setup** from the arrow beside **Review**.

### Platform support

The manifest declares Swift tools 6.0, iOS and iPadOS 17, and macOS 14. Package resources are processed by Xcode. Generated colors have Any, Dark, increased contrast and Dark increased contrast variants. Native references remain dynamic. A token that combines native and custom variants uses a native provider, so always use the public API instead of reading the fallback asset directly. Fixed artwork colors are available under `Theme.scale`. They never change with appearance.

Use `./Scripts/build-design-package.sh` to generate the Swift file and package and compile a separate client with both, including the copied preview and the larger example from the package, for Mac and generic iOS with phone and tablet targeting. This build-only check never launches an app or test bundle. Verify real materials, tint handling, control states, resolution of dynamic assets, and increased contrast on the intended device before shipping.

### Read the contrast report

The package’s `Documentation/ContrastReport.md` groups below-target custom pairs by editable role, then lists every pair, appearance, target, source, ratio and verdict. Exact values use opaque sRGB assignments. Dynamic references use the same representative estimates as **Preview** in Contrast Assistant. This keeps the report reproducible across Macs. Local AppKit estimates can differ. Estimates are design guidance and cannot certify accessibility. Materials, artwork and type scaling remain outside the report.

### Update a package

Choose **Review** (⌥⌘E) after an edit. The toolbar count compares changed roles with the last package written or opened in this window. The sheet checks the files on disk and groups changes by appearance. When a primary button color changes, compare the fill, label and contrast side by side. Dynamic colors resolve in the destination app. Expand **Files to update** to inspect the generated paths. If the package has no comparable color report, Chroma shows the file list alone.

Press Return for **Update Package** or Escape to cancel and keep your draft. Chroma checks the destination and generated files again before writing. If another edit reached the package during review, open a fresh review. **Up to Date** means the package already matches. A missing package stops the update. Choose **Choose Another Package** to select a different folder or name.

### Remember a package

By default, reopening a snapshot restores the module name only. Choose the existing package folder or its parent with the matching module name. To retain access, select **Remember this package on this Mac** in the folder picker or **Remember on This Mac** in the package menu. Chroma stores a local security-scoped bookmark for the package. New snapshots keep a link ID. Older snapshots can reconnect through **Remembered Packages**. Saving a snapshot never updates package files.

Choose **Forget This Package** to disconnect. You can also forget an unavailable folder under **Remembered Packages**. This removes the saved permission for every snapshot that uses the link. If macOS can no longer resolve a bookmark, choose the folder again.

### Package file safety

Keep `ChromaManifest.json` in source control. It records the module, stable token paths and SHA-256 checksums of generated files. Re-export verifies ownership before writing, leaves identical output untouched and preserves unrelated files. Put custom code in separate Swift files. A missing or edited generated file, symlink on an owned path, unsupported manifest or unowned collision stops export. Packages made without a manifest require a fresh destination.

Chroma stages replacement files, moves originals into a private backup, installs changed files and updates the manifest last. A failed install restores the originals. If rollback is interrupted, retain the reported backup folder, inspect its originals and restore them before retrying. Avoid concurrent external edits during export. A multi-file update does not provide crash-level atomicity.

## Make a one-time copy

Choose **Make a Copy** (⇧⌘E) from the arrow menu. Select **Palette** for the five fixed swatches or **Theme** for background, surface, primary text, accent, and on-accent.

Theme includes standard Light and Dark only. It converts native references to fixed sRGB samples. Use a Swift file or package if you need the other roles or increased contrast.

| Format | How to use it |
| --- | --- |
| Standalone SwiftUI | Copy the source into your target. Each file needs a unique prefix. |
| Xcode assets | Add the saved catalog to the app target, then choose **Copy Asset References**. The Swift code needs those assets. |
| CSS | Copy the custom properties, including dark mode overrides. |
| JSON | Save the tokens grouped by appearance. |

With the default `Chroma` prefix and Theme assets, the catalog companion supports this SwiftUI example.

```swift
Text("Start hike")
    .foregroundStyle(ChromaTheme.onAccent)
    .padding()
    .background(ChromaTheme.accent, in: .capsule)
```
