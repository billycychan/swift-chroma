#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
exec xcodebuild -project Chroma.xcodeproj -scheme Chroma -configuration Debug \
  -destination 'platform=macOS' -derivedDataPath .build/Xcode build
