// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Meal",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "Meal",
            targets: ["Meal"]),
    ],
    dependencies: [
        // 1. Alamofire (Eksternal) - Menggunakan versi terbaru
        .package(url: "https://github.com/Alamofire/Alamofire.git", .upToNextMajor(from: "5.9.1")),
        
        // 2. Core (DIKEMBALIKAN KE PATH LOKAL, KARENA BELUM DI-PUBLISH)
        .package(url: "https://github.com/nunutech40/MealsAppCore.git", from: "1.0.0"),
        
        // 3. InfraSharedMealsApp (Ini sudah REMOTE, versi 1.0.1)
        .package(url: "https://github.com/nunutech40/InfraSharedMealsApp.git", from: "1.0.1")
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "Meal",
            dependencies: [
                // Merujuk ke Core (di sini kita bisa pakai string karena path lokal)
                .product(name: "Core", package: "MealsAppCore"),
                
                // Merujuk ke produk 'InfraShared' dari package 'InfraSharedMealsApp'
                .product(name: "InfraShared", package: "InfraSharedMealsApp"),
                
                // Merujuk ke produk 'Alamofire'
                .product(name: "Alamofire", package: "Alamofire")
            ]
        ),
        
    ]
)
