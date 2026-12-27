# Chroma 1.0 release checklist

## Local archive

Run `./Scripts/check.sh --build-only` and review the current diff. Run `./Scripts/check.sh` with explicit approval for that run. Use `./Scripts/archive.sh` for a universal Release archive in `.build/Archives`. The script verifies local code signing, the icon and the privacy manifest. It never uploads anything. The default ad hoc archive uses `local.chroma.Chroma` and is for local review only. Xcode disables hardened runtime when signing ad hoc.

For manual review on a separate approved run, use an eligible Mac with Apple Intelligence and a Mac where it is unavailable. Check macOS 26 and the current macOS, light and dark appearances, VoiceOver, keyboard shortcuts, narrow windows and resizing. Try editing and undo, locked generation, copying scales, contrast, saving and reopening, prompts, all exports, cancellation and image extraction. Import a generated catalog in a disposable project and build the generated SwiftUI source. Record the exact build and any skipped environments.

## Signing and submission

- Choose a registered bundle identifier and confirm the team before distribution. Changing the identifier changes the sandbox. Plan a library migration before moving real users or data between identifiers.
- For a local team archive, select an account in Xcode and configure existing signing assets. Provide `CHROMA_TEAM` and `CHROMA_BUNDLE_ID` together when invoking `./Scripts/archive.sh`. Check the signing identity, entitlements and hardened runtime in the resulting archive. Increment the build number for each submitted build.
- Use Xcode Organizer to validate the intended distribution archive. Inspect the privacy report against [Apple’s required reason guidance](https://developer.apple.com/documentation/technotes/tn3183-adding-required-reason-api-entries-to-your-privacy-manifest). Check the sandbox, user-selected file access, SDK requirements and app metadata. Supply real support and privacy URLs, screenshots, review notes and accessibility details.
- Store validation, uploads, TestFlight distribution and publication require a separate authorized release decision. The local script performs none of these actions.

## Privacy review

The app has no remote client, tracking SDK, ads, accounts or analytics. Prompts use the on-device system model. Image sampling uses a local thumbnail. The app stores only explicitly saved project snapshots and metadata under Application Support. Catalog import reads selected color metadata without writing to the source. Export writes generated files and an ownership manifest at user-selected locations. The system clipboard can be shared across the user’s devices. The app does not manage clipboard retention or user-selected sync folders.

Chroma keeps workspace appearance preferences in its own user defaults. The privacy manifest declares this app-only use under CA92.1 and declares no tracking or data collection. The window material is composited by macOS without capturing desktop images. Inspect the final binary and any new dependencies before answering App Store privacy questions. Revisit these declarations for changes in storage or providers.

## Commercial model

The proposed launch model is one paid download with every tool included. The binary has no paywall, subscriptions, purchase flow or remote entitlement check. The owner can also release the same build free. Confirm demand, territories, price, support capacity and the [Paid Apps Agreement](https://developer.apple.com/help/app-store-connect/manage-agreements/sign-and-update-agreements) before choosing paid distribution. No price or agreement has been set by the project.

## Design system release checks

- Compile the generated Swift package in an independent iOS, iPadOS and macOS client with the build-only script. Verify dynamic colors on real supported destinations, including increased contrast.
- Inspect List, Detail and Settings for both device families. Check keyboard focus, VoiceOver labels, side-by-side appearances, inspection, interaction mode and narrow windows.
- Use disposable files for library migration, corrupt input protection, catalog mapping and regeneration. Exercise a missing destination, user-modified generated files and unrelated developer code. Verify one undo after applying a direction, repaired pairs or imported assets.
- Keep live on-device prompt quality, sandbox picker behavior and assistive-technology checks separate from deterministic suite results.
