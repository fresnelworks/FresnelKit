// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "FresnelKit",
    defaultLocalization: "en",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "FresnelKit",
            targets: ["FresnelKit"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/sparkle-project/Sparkle", from: "2.6.4")
    ],
    targets: [
        .target(
            name: "FresnelKit",
            dependencies: [
                .product(name: "Sparkle", package: "Sparkle")
            ],
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "FresnelKitTests",
            dependencies: ["FresnelKit"]
        )
    ]
)
