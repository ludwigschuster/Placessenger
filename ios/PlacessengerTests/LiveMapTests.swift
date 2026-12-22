import Foundation
import Observation
import SwiftData
import XCTest
import PeeDomain
import PeePersistence
@testable import PeeMap

@MainActor
final class LiveMapTests: XCTestCase {
    func testInitialLocationCentersOnceAndReducedAccuracyRemainsUsable() throws {
        let provider = SimulatedMapLocationProvider()
        let repository = try InMemoryPeeRepository()
        let controller = LiveMapController(location: provider, repositoryFactory: { repository })
        let first = try XCTUnwrap(MapCoordinate(latitude: 52.52, longitude: 13.405))
        let next = try XCTUnwrap(MapCoordinate(latitude: 52.521, longitude: 13.406))

        controller.start()
        provider.send(first, isApproximate: true)
        let initialRequest = try XCTUnwrap(controller.cameraRequest)
        XCTAssertEqual(initialRequest.coordinate, first)
        XCTAssertTrue(controller.state.isApproximate)

        provider.send(next, isApproximate: false)
        XCTAssertEqual(controller.state.currentLocation, next)
        XCTAssertEqual(controller.cameraRequest, initialRequest)
        controller.stop()
        XCTAssertNil(controller.state.currentLocation)
        XCTAssertEqual(provider.stopCount, 1)
    }

    func testManualMovementBeforeFirstFixPreventsUnexpectedCenteringAndRecenterIsExplicit() throws {
        let provider = SimulatedMapLocationProvider()
        let repository = try InMemoryPeeRepository()
        let controller = LiveMapController(location: provider, repositoryFactory: { repository })
        let location = try XCTUnwrap(MapCoordinate(latitude: 48.14, longitude: 11.58))

        controller.start()
        controller.userMovedMap()
        provider.send(location, isApproximate: false)
        XCTAssertNil(controller.cameraRequest)
        controller.recenter()
        XCTAssertEqual(controller.cameraRequest?.coordinate, location)
        let explicitRequest = controller.cameraRequest
        provider.send(try XCTUnwrap(MapCoordinate(latitude: 48.15, longitude: 11.59)), isApproximate: false)
        XCTAssertEqual(controller.cameraRequest, explicitRequest)
        controller.stop()
    }

    func testUnavailableLocationDoesNotProduceAReplacementOrEnableRecentering() throws {
        let provider = SimulatedMapLocationProvider()
        let repository = try InMemoryPeeRepository()
        let controller = LiveMapController(location: provider, repositoryFactory: { repository })
        controller.start()
        provider.fail(.denied)
        controller.recenter()

        XCTAssertEqual(controller.location.status, .denied)
        XCTAssertNil(controller.state.currentLocation)
        XCTAssertNil(controller.cameraRequest)
        controller.stop()
    }

    func testLostPermissionClearsPreviousLocationAndCameraRequest() throws {
        let provider = SimulatedMapLocationProvider()
        let repository = try InMemoryPeeRepository()
        let controller = LiveMapController(location: provider, repositoryFactory: { repository })
        controller.start()
        provider.send(try XCTUnwrap(MapCoordinate(latitude: 48.14, longitude: 11.58)), isApproximate: false)
        provider.fail(.restricted)

        XCTAssertEqual(controller.location.status, .restricted)
        XCTAssertNil(controller.state.currentLocation)
        XCTAssertNil(controller.cameraRequest)
        controller.stop()
    }

    func testLocationRecoveryDoesNotOverrideAnEarlierUserGesture() throws {
        var state = LiveMapState()
        let location = try XCTUnwrap(MapCoordinate(latitude: 48.14, longitude: 11.58))
        XCTAssertEqual(state.receiveLocation(location, isApproximate: false), location)
        state.userMovedMap()
        state.locationUnavailable()
        XCTAssertNil(state.receiveLocation(location, isApproximate: false))
    }

    func testMapLifecycleDoesNotStartConcurrentLocationUpdates() throws {
        let provider = SimulatedMapLocationProvider()
        let repository = try InMemoryPeeRepository()
        let controller = LiveMapController(location: provider, repositoryFactory: { repository })
        controller.start()
        controller.start()
        controller.stop()
        controller.stop()
        XCTAssertEqual(provider.startCount, 1)
        XCTAssertEqual(provider.stopCount, 1)
    }

    func testLocationCoordinatesRejectInvalidNumbers() {
        XCTAssertNil(MapCoordinate(latitude: .nan, longitude: 0))
        XCTAssertNil(MapCoordinate(latitude: 0, longitude: .infinity))
        XCTAssertNil(MapCoordinate(latitude: 90.01, longitude: 0))
        XCTAssertNil(MapCoordinate(latitude: 0, longitude: -180.01))
    }

    func testOnlyOwnNonRevokedReplicasBecomeMarkersAtTheirOrigin() throws {
        let own = try makeReplica(source: .authorOriginal)
        let foreign = try makeReplica(source: .intentionalRetrieval)
        let revokedOriginal = try makeReplica(source: .authorOriginal)
        let revoked = try LocalPeeReplica(
            pee: revokedOriginal.pee.revoked(
                by: revokedOriginal.pee.metadata.authorID,
                at: revokedOriginal.pee.metadata.publishedAt.addingTimeInterval(1)
            ),
            source: .authorOriginal,
            storedAt: revokedOriginal.storedAt
        )
        let repository = try InMemoryPeeRepository(initialReplicas: [own, foreign, revoked])
        let markers = try LocalMapRepository(repository: repository).markers()

        XCTAssertEqual(markers.count, 1)
        XCTAssertEqual(markers.first?.id, own.peeID)
        XCTAssertEqual(markers.first?.coordinate.latitude, own.pee.metadata.origin.latitude)
        XCTAssertEqual(markers.first?.coordinate.longitude, own.pee.metadata.origin.longitude)
    }

    func testEmptyAndReopenedPersistentStoreDoNotUsePreviewData() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("PlacessengerLiveMapTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try FileManager.default.removeItem(at: directory) }
        let replica = try makeReplica(source: .authorOriginal)
        let preview = try InMemoryPeeRepository(initialReplicas: [replica])
        let repository = try SwiftDataPeeRepository(directoryURL: directory)

        XCTAssertEqual(try LocalMapRepository(repository: preview).markers().count, 1)
        XCTAssertTrue(try LocalMapRepository(repository: repository).markers().isEmpty)
        try repository.save(replica)
        let reopened = try SwiftDataPeeRepository(directoryURL: directory)
        XCTAssertEqual(try LocalMapRepository(repository: reopened).markers().first?.id, replica.peeID)
    }

    func testActiveMapRefreshesAfterPersistentSave() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("PlacessengerLiveMapTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try FileManager.default.removeItem(at: directory) }
        let repository = try SwiftDataPeeRepository(directoryURL: directory)
        let provider = SimulatedMapLocationProvider()
        let controller = LiveMapController(location: provider, repositoryFactory: { repository })
        controller.start()
        XCTAssertTrue(controller.markers.isEmpty)

        let changed = expectation(description: "Map receives a persistent save")
        withObservationTracking {
            _ = controller.markers
        } onChange: {
            changed.fulfill()
        }
        let replica = try makeReplica(source: .authorOriginal)
        try repository.save(replica)
        await fulfillment(of: [changed], timeout: 2)
        XCTAssertEqual(controller.markers.first?.id, replica.peeID)

        let revoked = try LocalPeeReplica(
            pee: replica.pee.revoked(
                by: replica.pee.metadata.authorID,
                at: replica.pee.metadata.publishedAt.addingTimeInterval(1)
            ),
            source: .authorOriginal,
            storedAt: replica.storedAt
        )
        let revokedChange = expectation(description: "Map receives a persistent revocation")
        withObservationTracking {
            _ = controller.markers
        } onChange: {
            revokedChange.fulfill()
        }
        try repository.save(revoked)
        await fulfillment(of: [revokedChange], timeout: 2)
        XCTAssertTrue(controller.markers.isEmpty)
        controller.stop()
    }

    func testActiveMapRefreshesAfterRevocationFromAnotherRepository() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("PlacessengerLiveMapTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try FileManager.default.removeItem(at: directory) }
        let replica = try makeReplica(source: .authorOriginal)
        let reader = try SwiftDataPeeRepository(directoryURL: directory)
        try reader.save(replica)
        let writer = try SwiftDataPeeRepository(directoryURL: directory)
        let controller = LiveMapController(
            location: SimulatedMapLocationProvider(),
            repositoryFactory: { reader }
        )
        controller.start()
        XCTAssertEqual(controller.markers.first?.id, replica.peeID)

        let changed = expectation(description: "Map receives a revocation from another repository")
        withObservationTracking {
            _ = controller.markers
        } onChange: {
            changed.fulfill()
        }
        let revoked = try LocalPeeReplica(
            pee: replica.pee.revoked(
                by: replica.pee.metadata.authorID,
                at: replica.pee.metadata.publishedAt.addingTimeInterval(1)
            ),
            source: .authorOriginal,
            storedAt: replica.storedAt
        )
        try writer.save(revoked)
        await fulfillment(of: [changed], timeout: 2)
        XCTAssertTrue(controller.markers.isEmpty)
        controller.stop()
    }

    func testRepositoryFailureIsVisibleWithoutMockFallback() {
        let provider = SimulatedMapLocationProvider()
        let controller = LiveMapController(location: provider, repositoryFactory: {
            throw TestError.repositoryUnavailable
        })
        controller.start()
        XCTAssertTrue(controller.repositoryError)
        XCTAssertTrue(controller.markers.isEmpty)
        controller.stop()
    }

    private func makeReplica(source: PeeReplicaSource) throws -> LocalPeeReplica {
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let origin = try GeoLocation(
            latitude: 52.52,
            longitude: 13.405,
            capturedAt: date,
            horizontalAccuracyMeters: 8
        )
        let metadata = PeeMetadata(
            authorID: AuthorID(),
            origin: origin,
            publishedAt: date,
            title: "Test"
        )
        let pee = try Pee.publish(metadata: metadata, content: PeeContent(text: "Test"))
        return try LocalPeeReplica(pee: pee, source: source, storedAt: date)
    }
}

private enum TestError: Error {
    case repositoryUnavailable
}

@MainActor
private final class SimulatedMapLocationProvider: MapLocationProviding {
    var status: MapLocationStatus = .inactive
    var onLocation: ((MapCoordinate, Bool) -> Void)?
    var onUnavailable: (() -> Void)?
    private(set) var startCount = 0
    private(set) var stopCount = 0

    func start() {
        startCount += 1
        status = .locating
    }

    func stop() {
        stopCount += 1
        status = .inactive
        onUnavailable?()
    }

    func send(_ coordinate: MapCoordinate, isApproximate: Bool) {
        status = .available(isApproximate: isApproximate)
        onLocation?(coordinate, isApproximate)
    }

    func fail(_ status: MapLocationStatus) {
        self.status = status
        onUnavailable?()
    }
}
