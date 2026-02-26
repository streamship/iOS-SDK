// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "StreamshipSDK",
    platforms: [
        .iOS(.v14),
        .macOS(.v12)
    ],
    products: [
        .library(
            name: "StreamshipSDK",
            targets: ["StreamshipSDK"]
        )
    ],
    targets: [
        .target(
            name: "StreamshipSDK",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "StreamshipSDKTests",
            dependencies: ["StreamshipSDK"]
        )
    ]
)
