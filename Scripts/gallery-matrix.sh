#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
products=.build/Xcode/Build/Products/Debug
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
cat > "$scratch/main.swift" <<'SWIFT'
import ChromaCore

precondition(GallerySection.roles == Set(Token.allCases), "Missing Gallery roles")
print("| Section | Component, style or state | Explicit roles |")
print("|---|---|---|")
for section in GallerySection.catalog {
    precondition(Set(section.samples.map(\.title)).count == section.samples.count, section.title)
    for sample in section.samples {
        let roles = sample.node.roles.map(\.rawValue).sorted().joined(separator: ", ")
        let paint: String
        switch sample.node.content {
        case .native, .reference: paint = "System rendering with action.tint"
        default:
            precondition(!roles.isEmpty, sample.title)
            paint = roles
        }
        print("| \(section.title) | \(sample.title) | \(paint) |")
    }
}
SWIFT
xcrun swiftc -I "$products" "$products/ChromaCore.o" \
    Chroma/Studio/Gallery/Gallery{Actions,Catalog,Components,Controls,Node,Surfaces,SwiftUI,UIKit}.swift \
    "$scratch/main.swift" -o "$scratch/report"
"$scratch/report"
