// swift-tools-version:5.10
// Native macOS app (SwiftUI). Build the .app with ./build-app.sh; `swift build` alone has no resources.
import PackageDescription

let package = Package(
    name: "UnbloatMyTV",
    platforms: [.macOS(.v14)],
    dependencies: [
        // Our kits. AppShellKit brings Sparkle (updates from GitHub Releases) and the language choice.
        .package(url: "https://github.com/matguitarist/AppShellKit", from: "0.5.0"),
        // Snapshots of each page with a made-up device.
        .package(url: "https://github.com/matguitarist/AppTestKit", from: "0.4.0"),
        // Zips: checked paths, nothing half-written.
        .package(url: "https://github.com/matguitarist/ArchiveKit", from: "0.4.0"),
        // Runs adb and fastboot.
        .package(url: "https://github.com/matguitarist/ProcessKit", from: "0.5.0"),
        // Downloads with progress, resume, GitHub releases and SHA-256 checks.
        .package(url: "https://github.com/matguitarist/DownloadKit", from: "0.5.0"),
    ],
    targets: [
        .executableTarget(
            name: "UnbloatMyTV",
            dependencies: [
                .product(name: "AppShellUpdates", package: "AppShellKit"),
                .product(name: "AppTestKit", package: "AppTestKit"),
                .product(name: "ArchiveKit", package: "ArchiveKit"),
                .product(name: "ProcessKit", package: "ProcessKit"),
                .product(name: "DownloadKit", package: "DownloadKit"),
            ],
            path: "Sources/UnbloatMyTV"
        ),
    ]
)
