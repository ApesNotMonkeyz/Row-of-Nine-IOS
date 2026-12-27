// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CardEngine",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "CardEngine", targets: ["CardEngine"]),
        .library(name: "CardLayout", targets: ["CardLayout"])
    ],
    targets: [
        .target(name: "CardEngine"),
        .target(name: "CardLayout"),
        .testTarget(name: "CardEngineTests", dependencies: ["CardEngine"]),
        .testTarget(name: "CardLayoutTests", dependencies: ["CardLayout"])
    ]
)
