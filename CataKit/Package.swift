// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "CataKit",
    platforms: [.iOS(.v26), .macOS(.v14)],
    products: [
        .library(name: "Domain", targets: ["Domain"]),
        .library(name: "Data", targets: ["Data"]),
        .library(name: "ContentBundle", targets: ["ContentBundle"]),
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
        .library(name: "TestSupport", targets: ["TestSupport"]),
        .library(name: "GrapesFeature", targets: ["GrapesFeature"]),
        .library(name: "RegionsFeature", targets: ["RegionsFeature"]),
        .library(name: "SearchFeature", targets: ["SearchFeature"]),
        .library(name: "AboutFeature", targets: ["AboutFeature"]),
    ],
    targets: [
        .target(
            name: "Domain"
        ),
        .target(
            name: "ContentBundle",
            resources: [.copy("Content")]
        ),
        .target(
            name: "Data",
            dependencies: ["Domain", "ContentBundle"]
        ),
        .target(
            name: "DesignSystem"
        ),
        .target(
            name: "TestSupport",
            dependencies: ["Domain"]
        ),
        .target(
            name: "GrapesFeature",
            dependencies: ["Domain", "DesignSystem", "TestSupport"],
            resources: [.process("Strings")]
        ),
        .target(
            name: "RegionsFeature",
            dependencies: ["Domain", "DesignSystem", "TestSupport"],
            resources: [.process("Strings")]
        ),
        .target(
            name: "SearchFeature",
            dependencies: ["Domain", "DesignSystem", "TestSupport"],
            resources: [.process("Strings")]
        ),
        .target(
            name: "AboutFeature",
            dependencies: ["Domain", "DesignSystem", "TestSupport"],
            resources: [.process("Strings")]
        ),
        .testTarget(
            name: "DomainTests",
            dependencies: ["Domain", "TestSupport"]
        ),
        .testTarget(
            name: "DataTests",
            dependencies: ["Data", "TestSupport"]
        ),
        .testTarget(
            name: "ContentTests",
            dependencies: ["Data", "ContentBundle"]
        ),
        .testTarget(
            name: "GrapesFeatureTests",
            dependencies: ["GrapesFeature", "TestSupport"]
        ),
        .testTarget(
            name: "RegionsFeatureTests",
            dependencies: ["RegionsFeature", "TestSupport"]
        ),
        .testTarget(
            name: "SearchFeatureTests",
            dependencies: ["SearchFeature", "TestSupport"]
        ),
        .testTarget(
            name: "AboutFeatureTests",
            dependencies: ["AboutFeature", "TestSupport"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
