import Foundation
import XCTest
import PeeDomain
import PeeLocation
import PeePersistence
@testable import PeeApplication
@testable import PeeMap

@MainActor
final class LocalPeeApplicationTests: XCTestCase {
    func testCreationRestorationMapAndTerminalRevocation() async throws {
        let directory = try temporaryDirectory()
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let fix = try location(latitude: 48.14, longitude: 11.58, at: date)
        let app = makeApplication(directory: directory)
        let provider = TestLocation(result: .success(fix))
        let editor = PeeEditorModel(application: app, location: provider, now: { date })
        editor.title = "  Titel  "
        editor.message = "  Nachricht  "

        await editor.submit()

        XCTAssertEqual(editor.phase, .saved)
        XCTAssertEqual(provider.requestCount, 1)
        let original = try XCTUnwrap(app.ownReplicas.first)
        XCTAssertEqual(original.pee.metadata.origin, fix)
        XCTAssertEqual(original.pee.metadata.title, "Titel")
        XCTAssertEqual(try app.read(original.peeID).content.text, "Nachricht")
        let marker = try XCTUnwrap(LocalMapRepository(repository: app.repository()).markers().first)
        XCTAssertEqual(marker.coordinate.latitude, fix.latitude)
        XCTAssertEqual(marker.coordinate.longitude, fix.longitude)

        let reopened = makeApplication(directory: directory)
        reopened.refresh()
        XCTAssertFalse(reopened.loadFailed)
        XCTAssertEqual(try reopened.authorID(), original.pee.metadata.authorID)
        XCTAssertEqual(try reopened.read(original.peeID), original.pee)
        let nextFix = try location(latitude: 48.15, longitude: 11.59, at: date)
        let second = PeeEditorModel(
            application: reopened,
            location: TestLocation(result: .success(nextFix)),
            now: { date }
        )
        second.message = "Zweiter Pee"
        await second.submit()
        XCTAssertEqual(try reopened.read(original.peeID).metadata.origin, fix)
        XCTAssertEqual(try LocalMapRepository(repository: reopened.repository()).markers().count, 2)

        try reopened.revoke(original.peeID, at: date.addingTimeInterval(1))
        XCTAssertThrowsError(try reopened.read(original.peeID))
        XCTAssertFalse(try LocalMapRepository(repository: reopened.repository()).markers().contains { $0.id == original.peeID })

        let again = makeApplication(directory: directory)
        again.refresh()
        XCTAssertThrowsError(try again.read(original.peeID))
        XCTAssertThrowsError(try again.repository().save(original))
        XCTAssertEqual(again.ownReplicas.count, 2)
    }

    func testUnsuitableFixesAndLocationFailuresKeepInput() async throws {
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let cases: [(Result<GeoLocation, LocationFixAcquisitionError>, PeeEditorFailure)] = [
            (.success(try location(at: date.addingTimeInterval(-11))), .location(.staleFix)),
            (.success(try location(at: date, accuracy: 25.1)), .location(.insufficientAccuracy)),
            (.failure(.timedOut), .location(.timedOut)),
            (.failure(.cancelled), .location(.cancelled)),
            (.failure(.permissionDenied), .location(.permissionDenied)),
            (.failure(.reducedAccuracy), .location(.reducedAccuracy)),
        ]
        for (result, expected) in cases {
            let repository = try InMemoryPeeRepository()
            let app = memoryApplication(repository: repository)
            let editor = PeeEditorModel(application: app, location: TestLocation(result: result), now: { date })
            editor.title = "Titel"
            editor.message = "Bleibt erhalten"
            await editor.submit()
            XCTAssertEqual(editor.phase, .editing)
            XCTAssertEqual(editor.failure, expected)
            XCTAssertEqual(editor.message, "Bleibt erhalten")
            XCTAssertEqual(editor.title, "Titel")
            XCTAssertTrue(try repository.all().isEmpty)
        }
    }

    func testConcurrentSubmissionsProduceOnlyOnePee() async throws {
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let repository = try InMemoryPeeRepository()
        let app = memoryApplication(repository: repository)
        let provider = SuspendedLocation()
        let editor = PeeEditorModel(application: app, location: provider, now: { date })
        editor.message = "Eine Nachricht"
        let first = Task { await editor.submit() }
        while provider.continuation == nil { await Task.yield() }

        await editor.submit()
        XCTAssertEqual(provider.requestCount, 1)
        provider.continuation?.resume(returning: try location(at: date))
        await first.value
        XCTAssertEqual(editor.phase, .saved)
        XCTAssertEqual(try repository.all().count, 1)
    }

    func testCancellingEditorKeepsInputAndDoesNotSave() async throws {
        let repository = try InMemoryPeeRepository()
        let provider = CancellableLocation()
        let editor = PeeEditorModel(application: memoryApplication(repository: repository), location: provider)
        editor.message = "Bleibt erhalten"
        let task = Task { await editor.submit() }
        while !provider.started { await Task.yield() }

        task.cancel()
        await task.value
        XCTAssertEqual(editor.failure, .location(.cancelled))
        XCTAssertEqual(editor.message, "Bleibt erhalten")
        XCTAssertTrue(try repository.all().isEmpty)
    }

    func testFailedWriteRetriesWithFreshLocationWhenNothingWasStored() async throws {
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let repository = try InMemoryPeeRepository()
        let failing = FailOnceBeforeWriteRepository(base: repository)
        let provider = ChangingLocation(first: try location(at: date), second: try location(latitude: 49, at: date))
        let editor = PeeEditorModel(
            application: memoryApplication(repository: failing),
            location: provider,
            now: { date }
        )
        editor.message = "Erneuter Versuch"
        await editor.submit()
        XCTAssertEqual(editor.failure, .unconfirmedSave)
        XCTAssertTrue(try repository.all().isEmpty)

        await editor.submit()
        XCTAssertEqual(editor.phase, .saved)
        XCTAssertEqual(provider.requestCount, 2)
        XCTAssertEqual(try repository.all().first?.pee.metadata.origin.latitude, 49)
        XCTAssertEqual(try repository.all().count, 1)
    }

    func testSaveFailureAfterWriteStaysHiddenAcrossRestartUntilConfirmed() async throws {
        let directory = try temporaryDirectory()
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let base = try SwiftDataPeeRepository(directoryURL: directory)
        let failing = WriteThenFailRepository(base: base)
        let app = makeApplication(directory: directory, repository: failing)
        let editor = PeeEditorModel(
            application: app,
            location: TestLocation(result: .success(try location(at: date))),
            now: { date }
        )
        editor.message = "Nicht doppelt speichern"

        await editor.submit()
        XCTAssertEqual(editor.failure, .unconfirmedSave)
        XCTAssertEqual(editor.phase, .editing)
        XCTAssertEqual(editor.message, "Nicht doppelt speichern")
        XCTAssertEqual(try base.all().count, 1)
        XCTAssertTrue(try app.repository().all().isEmpty)
        XCTAssertTrue(try LocalMapRepository(repository: app.repository()).markers().isEmpty)

        let reopened = makeApplication(directory: directory)
        reopened.refresh()
        XCTAssertTrue(reopened.ownReplicas.isEmpty)
        XCTAssertTrue(try LocalMapRepository(repository: reopened.repository()).markers().isEmpty)
        let recovery = PeeEditorModel(
            application: reopened,
            location: TestLocation(result: .failure(.technicalFailure)),
            now: { date.addingTimeInterval(60) }
        )
        await recovery.submit()
        XCTAssertEqual(recovery.phase, .saved)
        XCTAssertEqual(reopened.ownReplicas.count, 1)
        XCTAssertEqual(try reopened.repository().all().count, 1)
        XCTAssertNil(reopened.pendingPeeID)
        XCTAssertEqual(try LocalMapRepository(repository: reopened.repository()).markers().count, 1)
    }

    func testIdentityAndPendingJournalAreStableAndExcludedFromBackup() throws {
        let directory = try temporaryDirectory()
        let identity = try LocalAuthorIdentityStore(directoryURL: directory).loadOrCreate(existingReplicas: [])
        XCTAssertEqual(try LocalAuthorIdentityStore(directoryURL: directory).loadOrCreate(existingReplicas: []), identity)
        let journal = LocalPendingCreationStore(directoryURL: directory)
        let id = PeeID()
        try journal.begin(id)
        XCTAssertEqual(try LocalPendingCreationStore(directoryURL: directory).load(), id)
        XCTAssertThrowsError(try journal.begin(PeeID()))
        for name in ["AuthorID", "PendingCreation"] {
            let url = directory.appendingPathComponent(name)
            XCTAssertEqual(try url.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup, true)
        }
        try journal.clear()
        XCTAssertNil(try journal.load())
    }

    func testIdentityRecoversSingleExistingAuthorAndRejectsConflicts() throws {
        let directory = try temporaryDirectory()
        let author = AuthorID()
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        func replica(author: AuthorID) throws -> LocalPeeReplica {
            let pee = try Pee.publish(
                metadata: PeeMetadata(
                    authorID: author,
                    origin: location(at: date),
                    publishedAt: date,
                    title: nil
                ),
                content: PeeContent(text: "Lokaler Test")
            )
            return try LocalPeeReplica(pee: pee, source: .authorOriginal, storedAt: date)
        }
        let original = try replica(author: author)
        let conflicting = try replica(author: AuthorID())
        let store = LocalAuthorIdentityStore(directoryURL: directory)

        XCTAssertEqual(try store.loadOrCreate(existingReplicas: [original]), author)
        XCTAssertThrowsError(try store.loadOrCreate(existingReplicas: [conflicting])) {
            guard case LocalAuthorIdentityError.conflictingAuthors = $0 else {
                return XCTFail("Expected a conflicting stored author.")
            }
        }
        XCTAssertThrowsError(try store.loadOrCreate(existingReplicas: [original, conflicting])) {
            guard case LocalAuthorIdentityError.conflictingAuthors = $0 else {
                return XCTFail("Expected multiple stored authors to be rejected.")
            }
        }
        XCTAssertEqual(try store.loadOrCreate(existingReplicas: [original]), author)
    }

    private func makeApplication(
        directory: URL,
        repository: (any PeeRepository)? = nil
    ) -> LocalPeeApplication {
        LocalPeeApplication(
            repositoryFactory: {
                if let repository { return repository }
                return try SwiftDataPeeRepository(directoryURL: directory)
            },
            identityFactory: { repository in
                try LocalAuthorIdentityStore(directoryURL: directory).loadOrCreate(existingReplicas: repository.all())
            },
            pendingStoreFactory: { LocalPendingCreationStore(directoryURL: directory) }
        )
    }

    private func memoryApplication(repository: any PeeRepository) -> LocalPeeApplication {
        LocalPeeApplication(
            repositoryFactory: { repository },
            identityFactory: { _ in AuthorID() },
            pendingStoreFactory: { InMemoryPendingCreationStore() }
        )
    }

    private func temporaryDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("PlacessengerApplicationTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try FileManager.default.removeItem(at: directory) }
        return directory
    }

    private func location(
        latitude: Double = 52.52,
        longitude: Double = 13.405,
        at date: Date,
        accuracy: Double = 5
    ) throws -> GeoLocation {
        try GeoLocation(latitude: latitude, longitude: longitude, capturedAt: date, horizontalAccuracyMeters: accuracy)
    }
}

@MainActor
private final class TestLocation: PeeLocationAcquiring {
    let result: Result<GeoLocation, LocationFixAcquisitionError>
    private(set) var requestCount = 0

    init(result: Result<GeoLocation, LocationFixAcquisitionError>) {
        self.result = result
    }

    func requestFix() async throws -> GeoLocation {
        requestCount += 1
        return try result.get()
    }
}

@MainActor
private final class SuspendedLocation: PeeLocationAcquiring {
    var continuation: CheckedContinuation<GeoLocation, Error>?
    private(set) var requestCount = 0

    func requestFix() async throws -> GeoLocation {
        requestCount += 1
        return try await withCheckedThrowingContinuation { continuation = $0 }
    }
}

@MainActor
private final class CancellableLocation: PeeLocationAcquiring {
    private(set) var started = false

    func requestFix() async throws -> GeoLocation {
        started = true
        try await Task.sleep(for: .seconds(3600))
        throw LocationFixAcquisitionError.technicalFailure
    }
}

@MainActor
private final class ChangingLocation: PeeLocationAcquiring {
    private let first: GeoLocation
    private let second: GeoLocation
    private(set) var requestCount = 0

    init(first: GeoLocation, second: GeoLocation) {
        self.first = first
        self.second = second
    }

    func requestFix() async throws -> GeoLocation {
        requestCount += 1
        return requestCount == 1 ? first : second
    }
}

@MainActor
private final class FailOnceBeforeWriteRepository: PeeRepository {
    private let base: any PeeRepository
    private var shouldFail = true

    init(base: any PeeRepository) { self.base = base }

    func save(_ replica: LocalPeeReplica) throws {
        if shouldFail {
            shouldFail = false
            throw TestError.writeFailed
        }
        try base.save(replica)
    }

    func find(peeID: PeeID) throws -> LocalPeeReplica? { try base.find(peeID: peeID) }
    func all() throws -> [LocalPeeReplica] { try base.all() }

    private enum TestError: Error { case writeFailed }
}

@MainActor
private final class WriteThenFailRepository: PeeRepository {
    private let base: any PeeRepository

    init(base: any PeeRepository) { self.base = base }

    func save(_ replica: LocalPeeReplica) throws {
        try base.save(replica)
        throw TestError.writeUnconfirmed
    }

    func find(peeID: PeeID) throws -> LocalPeeReplica? { try base.find(peeID: peeID) }
    func all() throws -> [LocalPeeReplica] { try base.all() }

    private enum TestError: Error { case writeUnconfirmed }
}
