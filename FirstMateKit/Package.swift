// swift-tools-version: 6.2
import PackageDescription

let interfaceSettings: [SwiftSetting] = [.defaultIsolation(MainActor.self)]

/// The ledgers are generic and run for every process on the Mac, but are called from other modules. Unless
/// the compiler may specialise them there, each reading costs several times as much.
let readingsSettings: [SwiftSetting] = [
    .unsafeFlags(["-cross-module-optimization"], .when(configuration: .release)),
]

let package = Package(
    name: "FirstMateKit",
    platforms: [.macOS(.v26)],
    products: [
        .library(
            name: "FirstMateKit",
            targets: [
                "FirstMateReadings", "FirstMateSystem", "FirstMateStorage", "FirstMateMonitoring", "FirstMateInterface",
            ]
        ),
        .library(name: "FirstMateSystem", targets: ["FirstMateSystem"]),
    ],
    targets: [
        .target(name: "FirstMateReadings", swiftSettings: readingsSettings),
        .target(name: "FirstMateSystem", dependencies: ["FirstMateReadings"]),
        .target(name: "FirstMateStorage", dependencies: ["FirstMateReadings"]),
        .target(name: "FirstMateMonitoring", dependencies: ["FirstMateReadings"]),
        .target(name: "FirstMateDesign", resources: [.process("Resources")], swiftSettings: interfaceSettings),
        .target(
            name: "FirstMateInterface",
            dependencies: ["FirstMateReadings", "FirstMateMonitoring", "FirstMateDesign"],
            swiftSettings: interfaceSettings
        ),
        .executableTarget(
            name: "FirstMate",
            dependencies: [
                "FirstMateReadings", "FirstMateSystem", "FirstMateStorage", "FirstMateMonitoring", "FirstMateInterface",
            ],
            swiftSettings: interfaceSettings
        ),
        .executableTarget(name: "FirstMateSound", dependencies: ["FirstMateSystem"]),
        .testTarget(name: "FirstMateReadingsTests", dependencies: ["FirstMateReadings"]),
        .testTarget(name: "FirstMateDesignTests", dependencies: ["FirstMateDesign"]),
        .testTarget(
            name: "FirstMateInterfaceTests",
            dependencies: ["FirstMateInterface", "FirstMateDesign"],
            swiftSettings: interfaceSettings
        ),
        .testTarget(name: "FirstMateStorageTests", dependencies: ["FirstMateStorage", "FirstMateReadings"]),
        .testTarget(name: "FirstMateSystemTests", dependencies: ["FirstMateSystem"]),
    ]
)
