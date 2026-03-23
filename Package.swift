// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "csv",
    platforms: [
        .macOS(.v15),
        .iOS(.v18),
        .tvOS(.v18),
        .watchOS(.v11),
        .visionOS(.v2),
    ],
    products: [
        .library(name: "CSV", targets: ["CSV"]),
        .library(name: "CSVNIO", targets: ["CSVNIO"]),
        .library(name: "CSVFluent", targets: ["CSVFluent"]),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-nio.git", from: "2.65.0"),
        .package(url: "https://github.com/vapor/fluent-kit.git", from: "1.48.0"),
    ],
    targets: [
        .target(
            name: "CSV"
        ),
        .target(
            name: "CSVNIO",
            dependencies: [
                "CSV",
                .product(name: "NIOCore", package: "swift-nio"),
            ]
        ),
        .target(
            name: "CSVFluent",
            dependencies: [
                "CSV",
                .product(name: "FluentKit", package: "fluent-kit"),
            ]
        ),
        .testTarget(
            name: "CSVTests",
            dependencies: ["CSV"]
        ),
    ]
)
