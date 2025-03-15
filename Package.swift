// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "SwiftUIRouter",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
        .tvOS(.v16),
        .watchOS(.v9)
    ],
    products: [
        // The library product that other projects will import.
        .library(
            name: "SwiftUIRouter",
            targets: ["SwiftUIRouter"]),
    ],
    dependencies: [],
    targets: [
        // The source code for the router library.
        .target(
            name: "SwiftUIRouter",
            dependencies: []),
    ]
)
