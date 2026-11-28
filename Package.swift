// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MCEdit",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "MCEditCore"),
        .executableTarget(name: "MCEdit", dependencies: ["MCEditCore"], exclude: ["Resources/en.lproj"], resources: [.copy("Resources/AppIcon.icns")]),
        .testTarget(name: "MCEditCoreTests", dependencies: ["MCEditCore"]),
    ],
    swiftLanguageModes: [.v5]
)
