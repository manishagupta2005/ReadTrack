// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "hl_test",
    platforms: [
        .macOS(.v13)
    ],
    dependencies: [
        .package(url: "https://github.com/appstefan/HighlightSwift.git", from: "1.0.0"),
    ],
    targets: [
        .executableTarget(
            name: "hl_test",
            dependencies: [
                .product(name: "HighlightSwift", package: "HighlightSwift")
            ]
        ),
    ]
)
