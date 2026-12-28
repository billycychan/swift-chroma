# Historical SwiftUI review

These examples compare `5f8f88d` with the revisions made during that review. Line numbers refer to those versions. For current behavior, see the [Studio guide](Studio.md).

## Chroma/Studio/ContrastSheet.swift

**Line 30 → lines 84–86. Give a useful draft a way back to the workspace.** The only exit discarded every trial. Apply now commits the four edited roles to one appearance in a single undo step. Cancel still discards the draft.

```swift
// Before
Button("Done") { dismiss() }

// After
Button("Apply Colors") {
    apply(draft)
    dismiss()
}
```

**Line 109 → line 205. Use the closure form of overlay.** The installed SwiftUI SDK marks the view argument overload as soft-deprecated. The color editor and prompt bar use the same correction.

```swift
// Before
.overlay(RoundedRectangle(cornerRadius: 14).stroke(.primary.opacity(0.1)))

// After
.overlay { RoundedRectangle(cornerRadius: 14).stroke(.primary.opacity(0.1)) }
```

## Chroma/Studio/StudioView.swift

**Lines 9–21 and 69–87 → lines 10 and 56–77. Keep mutually exclusive sheets in a single route.** The image URL and saved snapshot travel with their route. An editor and an export sheet can no longer both be requested by separate flags.

```swift
// Before
@State private var exporting = false
@State private var editing = false

// After
@State private var sheet: StudioSheet?
```

**Line 90 → line 85. Present the image error from its optional value.** The new alert receives the message directly and clears the binding on dismissal.

```swift
// Before
isPresented: Binding(get: { imageError != nil }, set: { if !$0 { imageError = nil } })

// After
.alert("Couldn’t open image", item: $imageError) { _ in
    Button("OK", role: .cancel) {}
} message: { error in
    Text(error)
}
```

## Chroma/Export/ExportSheet.swift

**Lines 72 and 80 → line 163. Present the save panel asynchronously.** The new implementation attaches the system panel to the active window and awaits the result. The existing rule against replacing catalogs still applies.

```swift
// Before
guard panel.runModal() == .OK, let url = panel.url else { return }

// After
guard let window = NSApp.keyWindow, await panel.beginSheetModal(for: window) == .OK,
    let url = panel.url
else { return }
```

## Chroma/Library/LibrarySheet.swift

**Line 72 → SavedPaletteCard.swift line 57. Scope deletion confirmation to the item.** Moving the alert to the card keeps the displayed name and destructive action together.

```swift
// Before
isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } })

// After
.alert("Delete palette?", isPresented: $confirmingDeletion) {
    Button("Delete", role: .destructive, action: remove)
    Button("Cancel", role: .cancel) {}
}
```

## Review priorities

1. Preserve the same role colors through editing, undo, save, reopen and export. These flows have automated coverage.
2. Exercise the system picker, file panels, drag targets and keyboard navigation on a Mac. Static previews cannot demonstrate the complete interaction.
3. Check VoiceOver traversal and increased text size in narrow windows. The table provides an alternative to targeting small elements in the phone illustration.
