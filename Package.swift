// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "shader",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [
        .library(name: "Shader", targets: ["Shader"]),
        .library(name: "Shader Test Support", targets: ["Shader Test Support"]),
        .library(name: "Shader Metal", targets: ["Shader Metal"]),
        .library(name: "Shader WebGPU", targets: ["Shader WebGPU"]),
    ],
    traits: [
        .trait(name: "Cardinal", description: "The target Shader Metal, which counts in Cardinal: kernels run through Apple's Metal."),
        .trait(name: "WebGPU", description: "The target Shader WebGPU: kernels and stages sent to a page's GPU."),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/numeric", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Shader",
            dependencies: [
                .product(name: "Numeric", package: "numeric")
            ],
            swiftSettings: [.enableExperimentalFeature("Extern")]
        ),
        .target(
            name: "Shader Metal",
            dependencies: [
                .target(name: "Shader"),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Cardinal"])),
            ]
        ),
        .target(
            name: "Shader WebGPU",
            dependencies: [
                .target(name: "Shader"),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["WebGPU"])),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["WebGPU"])),
            ],
            swiftSettings: [.enableExperimentalFeature("Extern")]
        ),
        .target(
            name: "Shader Test Support",
            dependencies: [
                .target(name: "Shader")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Shader Tests",
            dependencies: [
                .target(name: "Shader"),
                .target(name: "Shader Test Support"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "Shader Metal Tests",
            dependencies: [
                .target(name: "Shader"),
                .target(name: "Shader Metal"),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Cardinal"])),
            ]
        ),
        .testTarget(
            name: "Shader WebGPU Tests",
            dependencies: [
                .target(name: "Shader"),
                .target(name: "Shader WebGPU"),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["WebGPU"])),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["WebGPU"])),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
