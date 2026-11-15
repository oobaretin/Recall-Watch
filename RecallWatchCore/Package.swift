// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RecallWatchCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v13),
    ],
    products: [
        .library(name: "RecallWatchCore", targets: ["RecallWatchCore"]),
    ],
    targets: [
        .target(name: "RecallWatchCore"),
        .testTarget(
            name: "RecallWatchCoreTests",
            dependencies: ["RecallWatchCore"]
        ),
    ]
)