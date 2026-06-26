// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "FVShared",
    platforms: [.visionOS("2.0"), .macOS(.v14), .iOS(.v17)],
    products: [
        .library(name: "FVDomain", targets: ["FVDomain"]),
        .library(name: "FVData", targets: ["FVData"]),
        .library(name: "FVCore", targets: ["FVCore"]),
        .library(name: "FVSimulation", targets: ["FVSimulation"]),
        .library(name: "FVUI", targets: ["FVUI"])
    ],
    dependencies: [
        .package(url: "https://github.com/ratafani/ILSpatial", branch: "main"),
        .package(path: "../FlappyRealityAssets")
    ],
    targets: [
        .target(
            name: "FVDomain",
            dependencies: []
        ),
        .target(
            name: "FVData",
            dependencies: ["FVDomain"]
        ),
        .target(
            name: "FVCore",
            dependencies: ["FVDomain", "FVData"]
        ),
        .target(
            name: "FVSimulation",
            dependencies: [
                "FVDomain",
                "FVCore",
                .product(name: "ILSFoundation", package: "ILSpatial"),
                .product(name: "ILSEngine", package: "ILSpatial"),
                .product(name: "ILSHandTracking", package: "ILSpatial"),
                .product(name: "ILSSpatialAudio", package: "ILSpatial"),
                .product(name: "FlappyRealityAssets", package: "FlappyRealityAssets")
            ]
        ),
        .target(
            name: "FVUI",
            dependencies: [
                "FVDomain",
                "FVCore",
                "FVSimulation",
                "FVData",
                .product(name: "ILSFoundation", package: "ILSpatial"),
                .product(name: "ILSDesignSystem", package: "ILSpatial"),
                .product(name: "ILSEngine", package: "ILSpatial"),
                .product(name: "ILSHandTracking", package: "ILSpatial")
            ]
        )
    ]
)
