// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Backstage",
    platforms: [.macOS(.v15)],
    targets: [
        .executableTarget(
            name: "Backstage",
            path: "Sources/Backstage"
        )
    ]
)
