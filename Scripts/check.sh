#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ $# -gt 1 || ( $# == 1 && "$1" != --build-only ) ]]; then
  echo 'Usage: Scripts/check.sh [--build-only]' >&2
  exit 64
fi

echo "Linting Swift sources..."
xcrun swift-format lint --strict --recursive Chroma ChromaTests Packages/*/{Package.swift,Sources,Tests}
./Scripts/build.sh

if [[ $# == 1 ]]; then
  swift build --package-path Packages/ChromaCore --build-tests
  swift build --package-path Packages/ChromaIntelligence --build-tests
  xcodebuild -project Chroma.xcodeproj -scheme Chroma -configuration Debug \
    -destination 'platform=macOS' -derivedDataPath .build/Xcode build-for-testing
  echo "Compilation and lint passed. No tests executed."
else
  ./Scripts/test.sh core
  ./Scripts/test.sh intelligence
  ./Scripts/test.sh app
fi
