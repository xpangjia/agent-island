// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AgentIsland",
    platforms: [
        .macOS(.v14)
    ],
    targets: [
        .executableTarget(
            name: "AgentIsland",
            path: "Sources/AgentIsland",
            resources: [
                .copy("Resources")
            ],
            linkerSettings: [
                .unsafeFlags(["-Xlinker", "-sectcreate", "-Xlinker", "__TEXT", "-Xlinker", "__info_plist", "-Xlinker", "Sources/AgentIsland/Resources/Info.plist"])
            ]
        ),
        .executableTarget(
            name: "AgentIslandBridge",
            path: "Sources/AgentIslandBridge"
        ),
        .testTarget(
            name: "AgentIslandTests",
            dependencies: ["AgentIsland"],
            path: "Tests/AgentIslandTests"
        )
    ]
)
