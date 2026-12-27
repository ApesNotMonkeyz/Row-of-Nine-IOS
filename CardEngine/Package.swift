// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CardEngine",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "CardEngine", targets: ["CardEngine"])
    ],
    targets: [
        .target(name: "CardEngine"),
        .testTarget(name: "CardEngineTests", dependencies: ["CardEngine"])
    ]
)
