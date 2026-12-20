// swift-tools-version: 5.9

import PackageDescription

let package = Package(
  name: "flutter_vin",
  platforms: [
    .iOS("15.1")
  ],
  products: [
    .library(name: "flutter-vin", targets: ["flutter_vin"])
  ],
  dependencies: [
    .package(name: "FlutterFramework", path: "../FlutterFramework")
  ],
  targets: [
    .target(
      name: "flutter_vin",
      dependencies: [
        "VinKit",
        .product(name: "FlutterFramework", package: "FlutterFramework"),
      ]
    ),
    .binaryTarget(name: "VinKit", path: "Frameworks/VinKit.xcframework"),
  ]
)
