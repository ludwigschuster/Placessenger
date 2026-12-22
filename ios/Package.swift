// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "PlacessengerDomain",
    products: [
        .library(name: "PeeDomain", targets: ["PeeDomain"]),
    ],
    targets: [
        .target(
            name: "PeeDomain",
            path: "Placessenger/Models",
            sources: ["Pee.swift"]
        ),
        .testTarget(
            name: "PeeDomainTests",
            dependencies: ["PeeDomain"],
            path: "PlacessengerTests"
        ),
    ]
)
