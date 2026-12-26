// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "ChromaIntelligence",
    platforms: [.macOS(.v26)],
    products: [.library(name: "ChromaIntelligence", targets: ["ChromaIntelligence"])],
    dependencies: [.package(path: "../ChromaCore")],
    targets: [
        .target(name: "ChromaIntelligence", dependencies: ["ChromaCore"]),
        .testTarget(name: "ChromaIntelligenceTests", dependencies: ["ChromaIntelligence", "ChromaCore"]),
    ],
    swiftLanguageModes: [.v6]
)
