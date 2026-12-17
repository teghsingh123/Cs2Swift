// swift-tools-version: 5.9
// Only for building on Windows or Linux with xtool (xtool dev build --ipa). On a Mac project.yml is used.
import PackageDescription

let package = Package(
    name: "App15realistic",
    platforms: [.iOS(.v16)],
    products: [.library(name: "App15realistic", targets: ["App15realistic"])],
    targets: [.target(name: "App15realistic", path: "Sources", exclude: ["Assets.xcassets"])]
)
