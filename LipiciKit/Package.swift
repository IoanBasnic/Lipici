// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "LipiciKit",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "LipiciKit", targets: ["LipiciKit"]),
    ],
    targets: [
        .target(name: "LipiciKit"),
        .executableTarget(name: "MakeIcon", dependencies: ["LipiciKit"]),
        .testTarget(name: "LipiciKitTests", dependencies: ["LipiciKit"]),
    ]
)
