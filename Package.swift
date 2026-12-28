// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Flotte",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "Flotte", targets: ["Flotte"]),
        .executable(name: "FlotteTestRunner", targets: ["FlotteTestRunner"])
    ],
    targets: [
        .target(
            name: "FlotteTypes",
            path: "src/types"
        ),
        .target(
            name: "FlotteUtils",
            dependencies: ["FlotteTypes"],
            path: "src/utils"
        ),
        .target(
            name: "FlotteCore",
            dependencies: ["FlotteTypes", "FlotteUtils"],
            path: "src/core"
        ),
        .target(
            name: "FlotteServices",
            dependencies: ["FlotteTypes", "FlotteUtils", "FlotteCore"],
            path: "src/services"
        ),
        .target(
            name: "FlotteAdapters",
            dependencies: ["FlotteTypes", "FlotteUtils"],
            path: "src/adapters"
        ),
        .target(
            name: "FlotteUI",
            dependencies: ["FlotteTypes", "FlotteUtils", "FlotteServices"],
            path: "src/ui"
        ),
        .executableTarget(
            name: "Flotte",
            dependencies: [
                "FlotteTypes",
                "FlotteUtils",
                "FlotteCore",
                "FlotteServices",
                "FlotteAdapters",
                "FlotteUI"
            ],
            path: "src/app"
        ),
        .target(
            name: "TestHarnessModule",
            path: "tests/harness"
        ),
        .target(
            name: "UtilsTestsModule",
            dependencies: ["FlotteTypes", "FlotteUtils", "TestHarnessModule"],
            path: "tests/utils"
        ),
        .target(
            name: "CoreTestsModule",
            dependencies: ["FlotteTypes", "FlotteUtils", "FlotteCore", "TestHarnessModule"],
            path: "tests/core"
        ),
        .target(
            name: "ServicesTestsModule",
            dependencies: [
                "FlotteTypes",
                "FlotteServices",
                "FlotteAdapters",
                "TestHarnessModule"
            ],
            path: "tests/services"
        ),
        .target(
            name: "E2ETestsModule",
            dependencies: [
                "FlotteTypes",
                "FlotteUtils",
                "FlotteServices",
                "FlotteAdapters",
                "FlotteUI",
                "ServicesTestsModule",
                "TestHarnessModule"
            ],
            path: "tests/e2e"
        ),
        .executableTarget(
            name: "FlotteTestRunner",
            dependencies: [
                "TestHarnessModule",
                "UtilsTestsModule",
                "CoreTestsModule",
                "ServicesTestsModule",
                "E2ETestsModule"
            ],
            path: "tests/runner"
        )
    ]
)
