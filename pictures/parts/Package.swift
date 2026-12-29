// swift-tools-version: 6.0

import PackageDescription

// Renders the real views of Lipici with invented copies. It is not part of the app.
let package = Package(
    name: "Parts",
    platforms: [.macOS(.v14)],
    dependencies: [.package(path: "../../LipiciKit")],
    targets: [.executableTarget(name: "Parts", dependencies: ["LipiciKit"])]
)
