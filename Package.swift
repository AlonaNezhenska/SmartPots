// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "SmartPots",
    products: [
        .library(name: "CardKit", targets: ["CardKit"]),
        .library(name: "Pots", targets: ["Pots"]),
        .executable(name: "wallet-demo", targets: ["wallet-demo"])
    ],
    targets: [
        .target(name: "CardKit"),
        .target(name: "Pots"),
        .executableTarget(name: "wallet-demo", dependencies: ["CardKit", "Pots"]),
        .testTarget(name: "CardKitTests", dependencies: ["CardKit"]),
        .testTarget(name: "PotsTests", dependencies: ["Pots"])
    ]
)
