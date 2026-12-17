// swift-tools-version: 5.9
// Only for building on Windows or Linux with xtool (xtool dev build --ipa). On a Mac project.yml is used.
import PackageDescription

let package = Package(
    name: "__NAME__",
    platforms: [.iOS(.v16)],
    products: [.library(name: "__NAME__", targets: ["__NAME__"])],
    targets: [.target(name: "__NAME__", path: "Sources", exclude: ["Assets.xcassets"])]
)
