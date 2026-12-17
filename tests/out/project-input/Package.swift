// swift-tools-version: 5.9
// Only for building on Windows or Linux with xtool (xtool dev build --ipa). On a Mac project.yml is used.
import PackageDescription

let package = Package(
    name: "App17input",
    platforms: [.iOS(.v16)],
    products: [.library(name: "App17input", targets: ["App17input"])],
    targets: [.target(name: "App17input", path: "Sources", exclude: ["Assets.xcassets"])]
)
