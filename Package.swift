// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "Clauduo",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "ClauduoCore"),
        .executableTarget(name: "Clauduo", dependencies: ["ClauduoCore"]),
        .testTarget(name: "ClauduoCoreTests", dependencies: ["ClauduoCore"]),
    ],
    swiftLanguageModes: [.v5]
)
