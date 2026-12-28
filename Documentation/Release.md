# Chroma 1.0 release checklist

Use a [local archive](#local-archive) to inspect a build. For the Mac App Store, [configure signing in Xcode](#archive-in-xcode) and validate the intended distribution archive separately.

## Build and check

Each push to `main` triggers the **Default** workflow in Xcode Cloud. It builds the **Chroma** scheme for macOS. A newer push leaves earlier builds running.

- [ ] Record the commit, macOS version, Xcode version, and any skipped environments.
- [ ] Run `./Scripts/check.sh` for lint, compilation, and tests. For compilation and lint alone, run `./Scripts/check.sh --build-only`.
- [ ] Run `./Scripts/build-design-package.sh` to compile the generated Swift file and package in a separate client.
- [ ] Check dynamic colors, materials, and increased contrast on the target devices.

## Local archive

Run `./Scripts/archive.sh` from the repository root. Find the universal Release archive in `.build/Archives`. The script checks the signature, app icon, and privacy manifest. It never uploads anything.

The default ad hoc build uses `local.chroma.Chroma` for local review. A different bundle ID uses a separate sandbox. Saved palettes, preferences, and file permissions do not transfer automatically.

To use the intended team, first confirm the bundle ID is registered and the signing assets are available in Xcode. Then run the following command.

```sh
CHROMA_TEAM=RG2VZ3WQZW CHROMA_BUNDLE_ID=com.billycychan.chroma ./Scripts/archive.sh
```

## Archive in Xcode

1. Select the **Chroma** scheme and **Any Mac**. Open the app target’s **Signing & Capabilities** tab.
2. Enable automatic signing. Select team `RG2VZ3WQZW` and set the bundle ID to `com.billycychan.chroma`. Confirm the App Store Connect record uses that ID.
3. In **General**, check the version and increment the build number for each new submission.
4. Choose **Product → Archive**. In Organizer, check the version, build, and signing team.
5. Verify Apple silicon and Intel support, hardened runtime, App Sandbox, user-selected file access, and app-scoped bookmarks.

## Manual checks

- [ ] Try macOS 26 and the current macOS. Include Macs with and without Apple Intelligence.
- [ ] Inspect Summit’s List, Detail, and Settings on phone and desktop layouts. Check light and dark mode, narrow windows, keyboard focus, and VoiceOver.
- [ ] Try screen sampling, image extraction, copying shades, locked generation, prompt cancellation, and contrast fixes. Undo a change and check the prior values.
- [ ] Save and reopen snapshots. Use disposable files for migration and corrupt library checks.
- [ ] Try each export. Import a generated catalog into a disposable project. Verify the original files stay intact.
- [ ] Check missing destinations, external edits, and unrelated files during updates. Exercise the sandbox file picker and remembered permissions.

## Privacy review

Compare the final binary, dependencies, and Organizer privacy report with the [privacy manifest](../Chroma/PrivacyInfo.xcprivacy) and [Apple’s required reason guidance](https://developer.apple.com/documentation/technotes/tn3183-adding-required-reason-api-entries-to-your-privacy-manifest).

| Area | Expected behavior |
| --- | --- |
| Network | No remote client, accounts, analytics, tracking SDKs, or ads. |
| Input | Prompts use the on-device model. Images use local thumbnails. macOS composites the window without capturing desktop images. |
| Storage | Explicit snapshots live in Application Support. Preferences and optional destination bookmarks use local defaults. The manifest lists CA92.1 and declares no tracking or data collection. |
| Files | Catalog import reads the source. Exports write to user-selected locations, which may sync through other services. |
| Clipboard | The system can share copied content across devices. Chroma does not manage clipboard retention. |

## Before submission

- [ ] Confirm SDK requirements, support and privacy URLs, screenshots, review notes, and accessibility details.
- [ ] Decide whether to offer a free or paid download. The proposed paid version includes all tools. There are no in-app purchases or subscriptions. Confirm territories, price, support capacity, and the [Paid Apps Agreement](https://developer.apple.com/help/app-store-connect/manage-agreements/sign-and-update-agreements) for a paid release.
- [ ] Obtain separate authorization for Store validation, uploads, TestFlight distribution, and publication. Use Organizer to validate the intended distribution archive before upload.
