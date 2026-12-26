// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "ChromaCore",
    platforms: [.macOS(.v26)],
    products: [.library(name: "ChromaCore", targets: ["ChromaCore"])],
    targets: [
        .target(name: "ChromaCore"),
        .testTarget(name: "ChromaCoreTests", dependencies: ["ChromaCore"]),
    ],
    swiftLanguageModes: [.v6]
)
