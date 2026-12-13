// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "DeskFlow",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "DeskFlow", targets: ["DeskFlow"])
    ],
    targets: [
        .executableTarget(
            name: "DeskFlow",
            path: "Sources/DeskFlow",
            swiftSettings: [
                .swiftLanguageMode(.v5)
            ]
        )
    ]
)
