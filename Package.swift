// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "HealMap",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "HealMapKit",
            targets: ["HealMapKit"]
        )
    ],
    targets: [
        .target(
            name: "HealMapKit",
            path: "HealMapApp",
            exclude: [
                "Info.plist",
                "HealMapApp.swift"
            ]
        )
    ]
)
