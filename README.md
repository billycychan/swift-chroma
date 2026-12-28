# Chroma

Design colors for Apple apps on your Mac. Start with a hex value, a screen sample, or an image. Preview the colors on a sample iPhone or Mac interface, check contrast, then export a Swift file for Xcode.

Chroma runs on **macOS 26 or later** and saves snapshots locally. Apple Intelligence is optional and runs on device.

[Build from source](#build-from-source) · [Studio guide](Documentation/Studio.md) · [Xcode export](Documentation/Export.md) · [Keyboard shortcuts](Documentation/Studio.md#keyboard-shortcuts)

## Style your first button

1. In Welcome, enter `#277D87`. Compare the **Start hike** button in light and dark mode.
2. Choose **Use This Palette**. In Studio, click **Start hike** to inspect its colors.
3. Press ⇧⌘K to check contrast. Review any suggested changes before applying them.
4. Press ⌘S to save a local snapshot. Later edits stay in memory until you save another snapshot.
5. Choose **Use in Xcode** (⌥⌘E). Keep **Primary** and **On primary** selected, then choose **Save Swift File**.

Add `AppColors.swift` to your app target. With the default prefix, the button can use both colors directly.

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

To try another starting color, choose **Help → Welcome to Chroma**. Choose **Review Theme** to see what would change in your current project.

## Choose an export

| What you need | Where to start |
| --- | --- |
| Selected colors for one app | [Add a Swift file](Documentation/Export.md#add-a-swift-file-to-one-app) |
| A shared module with all roles, scales, assets, and contrast reports | [Export a Swift package](Documentation/Export.md#share-the-complete-system-as-a-swift-package) |
| Standalone SwiftUI, Xcode assets, CSS, or JSON | [Make a one-time copy](Documentation/Export.md#make-a-one-time-copy) |

## Build from source

Use Xcode 27 with Swift 6.4 or later. Open `Chroma.xcodeproj`, select the **Chroma** scheme and **My Mac**, then press ⌘R. You can also run these commands from the repository root.

```sh
./Scripts/build.sh
open .build/Xcode/Build/Products/Debug/Chroma.app
```

See the [release checklist](Documentation/Release.md) for signing and local archives.

## Explore the project

- [Studio guide](Documentation/Studio.md) covers editing, previews, contrast, and saved projects.
- [Settings](Documentation/Settings.md) lists defaults and when they take effect.
- [Gallery coverage](Documentation/Gallery.md) maps sample components to color roles.
- [Development guide](Documentation/Development.md) covers the source layout and checks.
- [Architecture](Documentation/Architecture.md) explains how Chroma generates, stores, and exports colors.
- [Product decisions](Documentation/Product.md) and [milestone history](Documentation/Roadmap.md) explain how the app evolved.
