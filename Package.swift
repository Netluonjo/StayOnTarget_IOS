// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "StayOnTarget1138",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "StayOnTarget1138",
            targets: ["StayOnTarget1138"]
        )
    ],
    dependencies: [],
    targets: [
        .target(
            name: "StayOnTarget1138",
            dependencies: [],
            path: "StayOnTarget1138",
            exclude: ["Info.plist"],
            resources: [
                .process("Assets.xcassets")
            ]
        )
    ]
)
