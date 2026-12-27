#!/bin/bash
# Build a separate SwiftPM client that imports the actual exported package.
# No app or test bundle is launched. All scratch files are disposable.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .build
work="$(mktemp -d "$PWD/.build/consumer.XXXXXX")"
trap 'rm -rf "$work"' EXIT

xcrun swiftc -swift-version 6 -emit-module -module-name ChromaCore -emit-library -static \
  -emit-module-path "$work/ChromaCore.swiftmodule" -o "$work/libChromaCore.a" \
  Packages/ChromaCore/Sources/ChromaCore/*.swift
cat > "$work/main.swift" <<'SWIFT'
import Foundation
import ChromaCore

let root = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
var system = DesignSystem(foundations: BrandFoundations(primary: Palette.sample.colors[3]))
// Exercise catalog-only, system-only and mixed native providers in the same consumer.
system.set(.color(.white), for: .textPrimary, in: .darkHigh)
let package = DesignPackage(system: system, name: "SummitTheme")
let preview = URL(fileURLWithPath: CommandLine.arguments[2])
try package.quickPreview.write(to: preview, atomically: true, encoding: .utf8)
for (path, data) in try package.files() {
    let file = root.appending(path: path)
    try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
    try data.write(to: file)
}
SWIFT
xcrun swiftc -swift-version 6 -I "$work" "$work/libChromaCore.a" \
  Chroma/Export/DesignPackage*.swift "$work/main.swift" -o "$work/generate"
mkdir -p "$work/Consumer/Sources/ThemeConsumer"
"$work/generate" "$work/SummitTheme" "$work/Consumer/Sources/ThemeConsumer/QuickPreview.swift"
cd "$work/Consumer"
cat > Package.swift <<'SWIFT'
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ThemeConsumer",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "ThemeConsumer", targets: ["ThemeConsumer"])],
    dependencies: [.package(path: "../SummitTheme")],
    targets: [.target(name: "ThemeConsumer", dependencies: ["SummitTheme"])]
)
SWIFT
cp ../SummitTheme/Documentation/ThemePreview.swift Sources/ThemeConsumer/
cat > Sources/ThemeConsumer/Consumer.swift <<'SWIFT'
import SwiftUI
import SummitTheme

#if canImport(UIKit)
import UIKit
func labelColor() -> UIColor { NativeTheme.text.primary }
#else
import AppKit
func labelColor() -> NSColor { NativeTheme.text.primary }
#endif

public struct Welcome: View {
    public init() {}
    public var body: some View {
        Text("Welcome")
            .foregroundStyle(Theme.text.primary)
            .background(Theme.surface.secondary)
            .border(Theme.scale.primary.tone500)
            .tint(Theme.brand.primary)
    }
}
SWIFT

for destination in 'platform=macOS' 'generic/platform=iOS'; do
  echo "Building the exported package and consumer for $destination"
  xcodebuild -scheme ThemeConsumer -destination "$destination" \
    -derivedDataPath "$work/DerivedData" CODE_SIGNING_ALLOWED=NO TARGETED_DEVICE_FAMILY=1,2 build
done
