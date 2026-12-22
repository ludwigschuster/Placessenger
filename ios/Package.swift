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
            dependencies: ["PeeDomain", "PeeApplication"],
            path: "Placessenger/Persistence",
            sources: [
                "BackupExclusionManager.swift",
                "InMemoryPeeRepository.swift",
                "LocalAuthorIdentityStore.swift",
                "LocalPendingCreationStore.swift",
                "PeePersistenceError.swift",
                "PersistedPeeRecord.swift",
                "SwiftDataPeeRepository.swift",
            ]
        ),
        .target(
            name: "PeeLocation",
            dependencies: ["PeeDomain"],
            path: "Placessenger/Location",
            sources: [
                "CoreLocationFixProvider.swift",
                "LocationFixProvider.swift",
                "LocationFixService.swift",
                "LocationTimeoutScheduler.swift",
            ]
        ),
        .target(
            name: "PeeMap",
            dependencies: ["PeeDomain"],
            path: "Placessenger/Map",
            exclude: ["NativeMapView.swift"],
            sources: ["LiveMapState.swift", "LiveMapController.swift", "MapLocationService.swift"]
        ),
        .target(
            name: "PeeApplication",
            dependencies: ["PeeDomain", "PeeLocation"],
            path: "Placessenger/Application"
        ),
        .testTarget(
            name: "PeeDomainTests",
            dependencies: ["PeeDomain", "PeePersistence", "PeeLocation", "PeeMap", "PeeApplication"],
            path: "PlacessengerTests"
        ),
    ]
)
