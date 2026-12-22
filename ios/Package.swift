// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "PlacessengerDomain",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "PeeDomain", targets: ["PeeDomain"]),
    ],
    targets: [
        .target(
            name: "PeeDomain",
            path: "Placessenger/Models",
            sources: ["Pee.swift", "PeeRepository.swift"]
        ),
        .target(
            name: "PeePersistence",
            dependencies: ["PeeDomain"],
            path: "Placessenger/Persistence",
            sources: [
                "BackupExclusionManager.swift",
                "InMemoryPeeRepository.swift",
                "PeePersistenceError.swift",
                "PersistedPeeRecord.swift",
                "SwiftDataPeeRepository.swift",
            ]
        ),
        .testTarget(
            name: "PeeDomainTests",
            dependencies: ["PeeDomain", "PeePersistence"],
            path: "PlacessengerTests"
        ),
    ]
)
