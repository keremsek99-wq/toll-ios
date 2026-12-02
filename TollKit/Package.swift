// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TollKit",
    platforms: [
        .iOS(.v17),
        .macOS(.v13)
    ],
    products: [
        .library(name: "TollKit", targets: ["TollKit"])
    ],
    targets: [
        .target(name: "TollKit"),
        .testTarget(name: "TollKitTests", dependencies: ["TollKit"])
    ]
)
