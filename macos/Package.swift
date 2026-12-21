// swift-tools-version:5.10
// Native macOS app (SwiftUI). Build the .app with ./build-app.sh; `swift build` alone has no resources.
import PackageDescription

let package = Package(
    name: "UnbloatMyTV",
    platforms: [.macOS(.v14)],
    dependencies: [
        // Updates: appcast + EdDSA-signed zip on GitHub Releases.
        .package(url: "https://github.com/sparkle-project/Sparkle", exact: "2.10.0"),
        // Downloads with progress, resume, GitHub releases and SHA-256 checks.
        .package(url: "https://github.com/matguitarist/DownloadKit", from: "0.4.0"),
    ],
    targets: [
        .executableTarget(
            name: "UnbloatMyTV",
            dependencies: [
                .product(name: "Sparkle", package: "Sparkle"),
                .product(name: "DownloadKit", package: "DownloadKit"),
            ],
            path: "Sources/UnbloatMyTV"
        ),
    ]
)
