// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NetworkManager",
    platforms: [
        .iOS(.v15),
        .macOS(.v12)
    ],
    products: [
        .library(
            name: "NetworkManager",
            targets: ["NetworkManager"]
        ),
    ],
    targets: [
        .target(
            name: "NetworkManager",
            // Adjust if your .swift files live in a subfolder, e.g. path: "Sources/NetworkManager"
            path: "Sources/NetworkManager"
        ),
    ]
)