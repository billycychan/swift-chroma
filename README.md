<p align="center">
  <img src="Chroma/Assets.xcassets/AppIcon.appiconset/AppIcon-128@2x.png" width="96" alt="">
</p>

<h1 align="center">Chroma</h1>

<p align="center">
  <strong>Design a palette on your Mac. Export adaptive colors for SwiftUI, UIKit, and AppKit.</strong>
</p>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="#build-from-source">Build</a> ·
  <a href="Documentation/Studio.md">Studio</a> ·
  <a href="Documentation/Export.md">Export</a> ·
  <a href="Documentation/Architecture.md">Architecture</a>
</p>

![Chroma Studio with the Start hike button selected in light and dark iPhone previews. The inspector shows its Swift name and color variants.](Documentation/Images/Chroma-Studio.jpg)

## Install

Chroma requires macOS 26 or later on Apple silicon or Intel.

### Homebrew

Run these commands in Terminal. If your version of Homebrew doesn't support `brew trust`, run only the second command.

```sh
brew trust --cask billycychan/tap/chroma
brew install --cask billycychan/tap/chroma
```

### Direct download

[Download Chroma 1.0.0 for Mac](https://github.com/billycychan/swift-chroma/releases/download/v1.0.0/Chroma-1.0.0.dmg). Open the DMG and drag **Chroma** to **Applications**.

## One button, four appearances

In the sample hiking app, the **Start hike** button pairs Iris (`#5B45D5`) with a white label. Switch to dark mode and the button turns lavender with a black label.

The swatches below use the same fill and text colors as the button. The last two show what changes with **Increase Contrast** turned on.

![Primary button fill and label colors. Light uses white on #5B45D5, dark uses black on #9896FF, increased contrast light uses white on #4522B5, and increased contrast dark uses black on #CDD0FF.](Documentation/Images/Primary-Action.png)

Add the generated [`AppColors.swift`](Documentation/Export.md#add-a-swift-file-to-one-app) to your target. Use the same two names in every appearance. SwiftUI picks the right colors at runtime.

```swift
Button {} label: {
	Label("Start hike", systemImage: "figure.hiking")
		.font(.headline)
		.foregroundStyle(.appActionOnPrimary)
		.padding(.horizontal, 22)
		.padding(.vertical, 10)
		.background(.appActionPrimary, in: .capsule)
}
.buttonStyle(.plain)
```

## Review a color change with your team

When your brand color changes, you can keep the same Swift names. Chroma lets you review the impact before you update a [shared Swift package](Documentation/Export.md#share-the-complete-system-as-a-swift-package).

- **Find affected controls.** Select a role like `action.primary` to highlight its uses in the [sample app](Documentation/Studio.md#preview-your-app). Switch to the [Gallery](Documentation/Gallery.md) to see native SwiftUI controls.
- **Check the label against its new fill.** The package includes a [contrast report](Documentation/Export.md#read-the-contrast-report) you can review in a pull request. It distinguishes exact ratios from estimates for system colors.
- **Protect local edits.** [Review the files and colors](Documentation/Export.md#update-a-package) that will change. Chroma checks `ChromaManifest.json` and [stops the update](Documentation/Export.md#package-file-safety) if someone edited a generated file.

The exported package has no external dependencies. It runs on iOS 17+, iPadOS 17+, and macOS 14+.

## Build from source

Use macOS 26 or later and Xcode 27 with Swift 6.4 or later. Open `Chroma.xcodeproj`, select **Chroma** and **My Mac**, then press ⌘R. Or run these commands from the repository root.

```sh
./Scripts/build.sh
open .build/Xcode/Build/Products/Debug/Chroma.app
```

To try the example with your own color, start on the Welcome screen.

1. Enter a hex color or sample your screen. Click **Start hike** to reveal the contrast ratios for both previews.
2. Choose **Use This Palette**. In Studio, click **Start hike** to inspect the fill. Press ⇧⌘K to [check contrast](Documentation/Studio.md#check-contrast).
3. Choose **Use in Xcode** (⌥⌘E). Keep **Primary** and **On primary** selected, then choose **Save Swift File**. [Add the file to your target](Documentation/Export.md#add-a-swift-file-to-one-app).

Already in Studio? Choose **Help → Welcome to Chroma** to try another color. You can also [start with an image or import an Xcode color catalog](Documentation/Studio.md#start-a-palette).

For a one-time export, [copy CSS, JSON, or Xcode assets](Documentation/Export.md#make-a-one-time-copy).

## Use Chroma with a coding agent

Copy the [`chroma-colors` skill folder](Documentation/Skills/chroma-colors) into your app's `.agents/skills/` directory. Open the app project in Codex and try this prompt.

> Use $chroma-colors to style the Continue button with our exported primary fill and label. Check both appearances and flag any missing roles.

For agents that read plain text, start with [llms.txt](llms.txt).

## Inside Chroma

[ChromaCore](Packages/ChromaCore/Sources/ChromaCore) computes the palette and contrast locally. Its [contrast repair algorithm](Packages/ChromaCore/Sources/ChromaCore/ContrastRepair.swift) tries lighter and darker shades in OKLCH. It rejects a fix if another passing pair would fail.

[ChromaIntelligence](Packages/ChromaIntelligence) uses Apple Intelligence on your Mac to suggest a starting color and harmony. You can design and export colors without Apple Intelligence. Press ⌘S to [save a local snapshot](Documentation/Studio.md#save-and-reopen-projects). Snapshots exclude prompt text.

To check the generated code, run [`./Scripts/build-design-package.sh`](Scripts/build-design-package.sh). It compiles the Swift file and package in a separate client for macOS and iOS.

[Development guide](Documentation/Development.md) · [Product decisions](Documentation/Product.md) · [Milestones](Documentation/Roadmap.md) · [Release checklist](Documentation/Release.md) · [Settings](Documentation/Settings.md) · [Shortcuts](Documentation/Studio.md#keyboard-shortcuts)
