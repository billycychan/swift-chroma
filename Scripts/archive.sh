#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

# Without a team and a registered identifier, produce a local ad hoc archive.
archive=".build/Archives/Chroma-$(date -u +%Y%m%d-%H%M%S).xcarchive"
mkdir -p .build/Archives
if [[ -e "$archive" ]]; then
  echo "An archive with this timestamp already exists." >&2
  exit 1
fi

set -- -project Chroma.xcodeproj -scheme Chroma -configuration Release \
  -destination 'generic/platform=macOS' -derivedDataPath .build/Xcode -archivePath "$archive"
if [[ -n "${CHROMA_TEAM:-}" || -n "${CHROMA_BUNDLE_ID:-}" ]]; then
  : "${CHROMA_TEAM:?Specify a development team}"
  : "${CHROMA_BUNDLE_ID:?Specify the registered application identifier}"
  set -- "$@" "DEVELOPMENT_TEAM=$CHROMA_TEAM" "PRODUCT_BUNDLE_IDENTIFIER=$CHROMA_BUNDLE_ID" \
      CODE_SIGN_STYLE=Automatic 'CODE_SIGN_IDENTITY=Apple Development'
else
  set -- "$@" DEVELOPMENT_TEAM= PRODUCT_BUNDLE_IDENTIFIER=local.chroma.Chroma \
      CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=-
  echo "Local ad hoc archive. Do not upload to the App Store."
fi
xcodebuild "$@" archive
app="$archive/Products/Applications/Chroma.app"
codesign --verify --strict --verbose "$app"
for arch in arm64 x86_64; do
  lipo "$app/Contents/MacOS/Chroma" -verify_arch "$arch"
done
bundle_id=$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist")
[[ "$bundle_id" == "${CHROMA_BUNDLE_ID:-local.chroma.Chroma}" ]] || {
  echo "Unexpected bundle identifier: $bundle_id" >&2
  exit 1
}
signature=$(codesign -dv --verbose=2 "$app" 2>&1)
if [[ -n "${CHROMA_TEAM:-}" ]]; then
  grep -Fx "TeamIdentifier=$CHROMA_TEAM" <<< "$signature"
else
  grep -Fx 'Signature=adhoc' <<< "$signature"
fi
plutil -lint "$app/Contents/Resources/PrivacyInfo.xcprivacy"
test -s "$app/Contents/Resources/AppIcon.icns" || { echo "Missing app icon" >&2; exit 1; }
echo "Archive created at $archive"
