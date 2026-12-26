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
  echo "Local ad hoc archive. Do not upload to the App Store."
fi
xcodebuild "$@" archive
app="$archive/Products/Applications/Chroma.app"
codesign --verify --strict --verbose "$app"
plutil -lint "$app/Contents/Resources/PrivacyInfo.xcprivacy"
test -s "$app/Contents/Resources/AppIcon.icns" || { echo "Missing app icon" >&2; exit 1; }
echo "Archive created at $archive"
