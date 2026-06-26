// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "FlappyRealityAssets",
    platforms: [.visionOS("2.0")],
    products: [
        .library(name: "FlappyRealityAssets", targets: ["FlappyRealityAssets"]),
    ],
    targets: [
        .target(name: "FlappyRealityAssets", resources: [.process("FlappyRealityAssets.rkassets"), .process("kicau.wav")])
    ]
)
