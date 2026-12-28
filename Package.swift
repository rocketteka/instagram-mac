// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "InstagramMac",
    platforms: [.macOS(.v12)],
    targets: [
        .executableTarget(
            name: "InstagramMac",
            path: "Sources/InstagramMac"
        )
    ]
)
