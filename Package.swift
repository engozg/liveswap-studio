// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LiveSwapStudio",
    defaultLocalization: "tr",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "LiveSwapCore",
            targets: ["LiveSwapCore"]
        ),
        .executable(
            name: "LiveSwapStudio",
            targets: ["LiveSwapStudio"]
        )
    ],
    targets: [
        .target(
            name: "LiveSwapCore",
            path: "Sources/LiveSwapCore",
            swiftSettings: [
                .swiftLanguageMode(.v5)
            ]
        ),
        .executableTarget(
            name: "LiveSwapStudio",
            dependencies: ["LiveSwapCore"],
            path: "Sources/LiveSwapStudio",
            swiftSettings: [
                .swiftLanguageMode(.v5)
            ]
        ),
        .testTarget(
            name: "LiveSwapStudioTests",
            dependencies: ["LiveSwapCore"],
            path: "Tests/LiveSwapStudioTests",
            swiftSettings: [
                .swiftLanguageMode(.v5)
            ]
        )
    ]
)
