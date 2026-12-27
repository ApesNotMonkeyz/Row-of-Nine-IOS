// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CardEngine",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "CardEngine", targets: ["CardEngine"]),
        .library(name: "CardLayout", targets: ["CardLayout"]),
        .library(name: "CardBots", targets: ["CardBots"])
    ],
    targets: [
        .target(name: "CardEngine"),
        .target(name: "CardLayout"),
        .target(name: "CardBots", dependencies: ["CardEngine"]),
        // Known games that prove the engine is not tied to one. Not a product, so not in the app.
        .target(name: "SampleGames", dependencies: ["CardEngine", "CardBots"]),
        .testTarget(name: "CardEngineTests", dependencies: ["CardEngine", "CardBots"]),
        .testTarget(name: "CardLayoutTests", dependencies: ["CardLayout"]),
        .testTarget(name: "SampleGamesTests", dependencies: ["SampleGames"])
    ]
)
