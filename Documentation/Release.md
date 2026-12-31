# Chroma release checklist

Use a [local archive](#local-archive) to inspect a build. For direct distribution, [publish a DMG and Homebrew cask](#publish-a-dmg-and-homebrew-cask). For the Mac App Store, [configure signing in Xcode](#archive-in-xcode) and validate the intended distribution archive separately.

## Build and check

Each push to `main` triggers the **Default** workflow in Xcode Cloud. It archives the **Chroma** scheme for macOS and distributes the build to **Chroma Internal** in TestFlight. A newer push leaves earlier builds running. The app target declares `ITSAppUsesNonExemptEncryption = NO` so App Store Connect can process each archive without a separate export-compliance answer. Revisit that declaration if the app or its dependencies begin using non-exempt encryption.

- [ ] Record the commit, macOS version, Xcode version, and any skipped environments.
- [ ] Run `./Scripts/check.sh` for lint, compilation, and tests. For compilation and lint alone, run `./Scripts/check.sh --build-only`.
- [ ] Run `./Scripts/build-design-package.sh` to compile the generated Swift file and package in a separate client.
- [ ] Check dynamic colors, materials, and increased contrast on the target devices.

## Publish a DMG and Homebrew cask

After completing the checks above, merge the intended release into `main` through the usual review process. Use a clean checkout with the same files as GitHub `main`. The command builds that exact tree and tags the remote commit. It never merges branches or changes the Xcode project.

### Set up the release Mac

- Select Xcode 27 or later. Sign in to team `RG2VZ3WQZW`. The login keychain needs an Apple Development identity and a Developer ID Application identity with its private key. If several match, set `CHROMA_SIGNING_SHA1` to the Developer ID fingerprint from `security find-identity -v -p codesigning`.
- Authenticate `gh` with write access to `billycychan/swift-chroma` and `billycychan/homebrew-tap`. Configure `asc` for the same Apple team. Check access with `asc notarization list --limit 1`. Keep credentials in the keychain.
- Have Python 3.9 or later, Ruby and `uvx` on your path. Ruby checks the cask syntax. `uvx` runs the pinned version of `dmgbuild` in isolation to lay out the app and Applications shortcut in Finder.

### Publish

Replace `1.0.1` with the new stable version. Add `--dry-run` to check the source, version, signing identity, service access and cask syntax without building or publishing.

```sh
./Scripts/release.py 1.0.1
```

The command sets the marketing version and build number to the supplied version for this archive. It runs `check.sh --build-only` and `build-design-package.sh` in a temporary checkout. Run the test suites separately before release.

The script signs the universal app and DMG, submits each to Apple, and staples both tickets. It checks Gatekeeper and the mounted app, then uploads the DMG and its SHA-256 file to a GitHub draft. After verifying both uploads it publishes the release, downloads it again, and updates only the version and checksum in the [Homebrew cask](https://github.com/billycychan/homebrew-tap/blob/stable/Casks/chroma.rb).

### Recover from an interruption

- If notarization fails, use the printed submission ID with `asc notarization log --id ID`. Fix the problem before retrying.
- If a draft exists, inspect its files and target on GitHub. The script refuses to replace a draft or tag. Resolve the draft before starting a new build.
- If GitHub published the release but Homebrew failed, run `./Scripts/release.py --resume 1.0.1`. This verifies the latest public download and finishes the cask update without rebuilding. Add `--dry-run` to verify only. A newer cask or a different checksum for the same version stops the update.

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
