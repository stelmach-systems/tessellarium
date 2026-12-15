// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Tessellarium",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "Tessellarium",
            path: "Sources/Tessellarium"
        ),
        .testTarget(
            name: "TessellariumTests",
            dependencies: ["Tessellarium"],
            path: "Tests/TessellariumTests"
        ),
    ]
)
