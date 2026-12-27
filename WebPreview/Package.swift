// swift-tools-version: 6.0
import PackageDescription

/// The card engine compiled to WebAssembly, for trying the game in a browser. Not part of
/// the iOS app. Build it with build.sh.
let package = Package(
    name: "WebPreview",
    dependencies: [.package(path: "../CardEngine")],
    targets: [
        .executableTarget(
            name: "WebPreview",
            dependencies: [
                .product(name: "CardEngine", package: "CardEngine"),
                .product(name: "CardLayout", package: "CardEngine"),
                .product(name: "CardBots", package: "CardEngine"),
                .product(name: "SampleGames", package: "CardEngine")
            ],
            linkerSettings: [
                .unsafeFlags(["-Xclang-linker", "-mexec-model=reactor", "-Xlinker", "--strip-all"])
            ]
        )
    ]
)
