#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ $# == 1 ]]; then
  case "$1" in
    core) exec swift test --package-path Packages/ChromaCore ;;
    intelligence) exec swift test --package-path Packages/ChromaIntelligence ;;
    app)
      exec xcodebuild -project Chroma.xcodeproj -scheme Chroma -configuration Debug \
        -destination 'platform=macOS' -derivedDataPath .build/Xcode test -only-testing:ChromaTests
      ;;
  esac
fi
echo 'Usage: Scripts/test.sh core|intelligence|app' >&2
exit 64
