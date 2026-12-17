// swift-tools-version: 5.9
// Only for building on Windows or Linux with xtool (xtool dev build --ipa). On a Mac project.yml is used.
import PackageDescription

let package = Package(
    name: "App14forms",
    platforms: [.iOS(.v16)],
    products: [.library(name: "App14forms", targets: ["App14forms"])],
    targets: [.target(name: "App14forms", path: "Sources", exclude: ["Assets.xcassets"])]
)
