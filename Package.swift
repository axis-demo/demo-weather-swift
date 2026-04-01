// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WeatherApp",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "weather", targets: ["WeatherApp"])
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "WeatherApp",
            path: "Sources/WeatherApp"
        ),
        .testTarget(
            name: "WeatherAppTests",
            dependencies: ["WeatherApp"],
            path: "Tests/WeatherAppTests"
        )
    ]
)
