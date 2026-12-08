// swift-tools-version:5.9
import PackageDescription

let package = Package(
  name: "flutter_voximplant_darwin",
  platforms: [
    .iOS(.v13),
    .macOS(.v11),
  ],
  products: [
    .library(
      name: "flutter-voximplant-darwin",
      targets: ["flutter_voximplant_darwin"]
    ),
  ],
  dependencies: [
    .package(name: "FlutterFramework", path: "../FlutterFramework"),
    .package(
      url: "https://github.com/voximplant/ios-sdk-releases.git",
      exact: "3.5.0"
    ),
  ],
  targets: [
    .target(
      name: "flutter_voximplant_darwin",
      dependencies: [
        .product(name: "FlutterFramework", package: "FlutterFramework"),
        .product(name: "VoximplantCore", package: "ios-sdk-releases"),
        .product(name: "VoximplantCalls", package: "ios-sdk-releases"),
      ],
      path: "Sources/flutter_voximplant_darwin",
      resources: [
        .process("PrivacyInfo.xcprivacy"),
      ]
    ),
  ]
)
