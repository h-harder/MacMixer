// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MacMixer",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "MacMixer", targets: ["MacMixer"])
    ],
    targets: [
        .executableTarget(
            name: "MacMixer",
            path: "MacMixer",
            resources: [
                .process("Assets.xcassets")
            ]
        )
    ]
)
