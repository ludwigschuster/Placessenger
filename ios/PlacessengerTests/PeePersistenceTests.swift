import Foundation
import XCTest
import PeeDomain
@testable import PeePersistence

@MainActor
final class PeePersistenceTests: XCTestCase {
    func testFileStoreRestoresOwnAndIntentionallyRetrievedPeesAfterReinitialization() throws {
        let directory = try makeTemporaryDirectory()
        let publishedAt = Date(timeIntervalSinceNow: -86_400)
        let ownReplica = try makeReplica(
            publishedAt: publishedAt,
            source: .authorOriginal,
            text: "Eigener Pee"
        )
        let retrievedReplica = try makeReplica(
            publishedAt: publishedAt,
            source: .intentionalRetrieval,
            text: "Bewusst abgerufener Pee"
        )

        do {
            let repository = try SwiftDataPeeRepository(directoryURL: directory)
            try repository.save(ownReplica)
            try repository.save(retrievedReplica)
        }

        let reopenedRepository = try SwiftDataPeeRepository(directoryURL: directory)
        let restored = try reopenedRepository.all()

        XCTAssertEqual(restored.count, 2)
        XCTAssertEqual(try reopenedRepository.find(peeID: ownReplica.peeID), ownReplica)
        XCTAssertEqual(try reopenedRepository.find(peeID: retrievedReplica.peeID), retrievedReplica)
        XCTAssertEqual(Set(restored.map(\.source)), [.authorOriginal, .intentionalRetrieval])
        XCTAssertEqual(restored.first?.pee.metadata.origin.latitude, ownReplica.pee.metadata.origin.latitude)
        XCTAssertEqual(restored.first?.pee.metadata.origin.longitude, ownReplica.pee.metadata.origin.longitude)
    }

    func testStorePersistsRevocationAndRejectsReactivation() throws {
        let directory = try makeTemporaryDirectory()
        let original = try makeReplica(source: .authorOriginal)
        let revokedPee = try original.pee.revoked(
            by: original.pee.metadata.authorID,
            at: original.pee.metadata.publishedAt.addingTimeInterval(30)
        )
        let revokedReplica = try LocalPeeReplica(
            pee: revokedPee,
            source: original.source,
            storedAt: original.storedAt
        )

        do {
            let repository = try SwiftDataPeeRepository(directoryURL: directory)
            try repository.save(original)
            try repository.save(revokedReplica)
        }

        let reopenedRepository = try SwiftDataPeeRepository(directoryURL: directory)
        XCTAssertEqual(try reopenedRepository.find(peeID: original.peeID), revokedReplica)
        XCTAssertThrowsError(try reopenedRepository.save(original)) {
            guard case PeePersistenceError.revokedPeeCannotBeReactivated = $0 else {
                return XCTFail("Expected a revoked Pee to remain terminal.")
            }
        }
        XCTAssertEqual(try reopenedRepository.find(peeID: original.peeID), revokedReplica)
    }

    func testDuplicateIdentityIsIdempotentButImmutableContentConflicts() throws {
        let directory = try makeTemporaryDirectory()
        let original = try makeReplica(source: .authorOriginal)
        let changedPee = try makePee(
            id: original.peeID,
            publishedAt: original.pee.metadata.publishedAt,
            authorID: original.pee.metadata.authorID,
            text: "Geänderter Inhalt"
        )
        let changedReplica = try LocalPeeReplica(
            pee: changedPee,
            source: original.source,
            storedAt: original.storedAt
        )
        let repository = try SwiftDataPeeRepository(directoryURL: directory)

        try repository.save(original)
        try repository.save(original)
        XCTAssertThrowsError(try repository.save(changedReplica)) {
            guard case PeePersistenceError.immutableDataConflict = $0 else {
                return XCTFail("Expected immutable Pee data to reject a content conflict.")
            }
        }
        XCTAssertEqual(try repository.find(peeID: original.peeID), original)
    }

    func testBackupExclusionIsAppliedToStoreDirectoryAndCreatedFiles() throws {
        let directory = try makeTemporaryDirectory()
        let replica = try makeReplica(source: .authorOriginal)
        let repository = try SwiftDataPeeRepository(directoryURL: directory)
        try repository.save(replica)

        let urls = try allFileSystemEntries(under: directory)
        XCTAssertFalse(urls.isEmpty)
        XCTAssertTrue(urls.contains { $0.lastPathComponent == "Pees.store" })
        for url in [directory] + urls {
            let values = try url.resourceValues(forKeys: [.isExcludedFromBackupKey])
            XCTAssertEqual(values.isExcludedFromBackup, true, "Backup exclusion missing for \(url.lastPathComponent)")
        }
    }

    func testBackupExclusionCoversSQLiteSidecarFiles() throws {
        let directory = try makeTemporaryDirectory()
        let sidecars = [
            directory.appendingPathComponent("Pees.store-wal"),
            directory.appendingPathComponent("Pees.store-shm"),
        ]
        for sidecar in sidecars {
            try Data("test-only sidecar fixture".utf8).write(to: sidecar)
        }

        try BackupExclusionManager(
            directoryURL: directory,
            fileManager: .default
        ).refresh()

        for sidecar in sidecars {
            let values = try sidecar.resourceValues(forKeys: [.isExcludedFromBackupKey])
            XCTAssertEqual(values.isExcludedFromBackup, true)
        }
    }

    func testInitializationFailureDoesNotReplaceExistingStoreData() throws {
        let directory = try makeTemporaryDirectory()
        let storeURL = directory.appendingPathComponent("Pees.store")
        let existingBytes = Data("existing store marker".utf8)
        try existingBytes.write(to: storeURL)

        XCTAssertThrowsError(try SwiftDataPeeRepository(directoryURL: directory)) { error in
            guard case PeePersistenceError.initializationFailed = error else {
                return XCTFail("Expected initialization to report the invalid existing store.")
            }
        }
        XCTAssertEqual(try Data(contentsOf: storeURL), existingBytes)
    }

    func testInMemoryRepositoryKeepsPreviewDataOutOfConfiguredPersistentStore() throws {
        let directory = try makeTemporaryDirectory()
        let replica = try makeReplica(source: .authorOriginal)
        let previewRepository = try InMemoryPeeRepository(initialReplicas: [replica])
        let persistentRepository = try SwiftDataPeeRepository(directoryURL: directory)

        XCTAssertEqual(try previewRepository.find(peeID: replica.peeID), replica)
        XCTAssertNil(try persistentRepository.find(peeID: replica.peeID))
    }

    private func makeTemporaryDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("PlacessengerPersistenceTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock {
            try FileManager.default.removeItem(at: directory)
        }
        return directory
    }

    private func allFileSystemEntries(under directory: URL) throws -> [URL] {
        let enumerator = FileManager.default.enumerator(
            at: directory,
            includingPropertiesForKeys: [.isDirectoryKey, .isSymbolicLinkKey]
        )
        var urls: [URL] = []
        while let url = enumerator?.nextObject() as? URL {
            urls.append(url)
        }
        return urls
    }

    private func makeReplica(
        publishedAt: Date = Date(timeIntervalSinceNow: -60),
        source: PeeReplicaSource,
        text: String = "Text am Ort."
    ) throws -> LocalPeeReplica {
        let pee = try makePee(
            publishedAt: publishedAt,
            authorID: AuthorID(),
            text: text
        )
        return try LocalPeeReplica(
            pee: pee,
            source: source,
            storedAt: publishedAt.addingTimeInterval(10)
        )
    }

    private func makePee(
        id: PeeID = PeeID(),
        publishedAt: Date,
        authorID: AuthorID,
        text: String
    ) throws -> Pee {
        let location = try GeoLocation(
            latitude: 52.52,
            longitude: 13.405,
            capturedAt: publishedAt.addingTimeInterval(-5),
            horizontalAccuracyMeters: 8
        )
        let metadata = PeeMetadata(
            id: id,
            authorID: authorID,
            origin: location,
            publishedAt: publishedAt,
            title: "Test Pee"
        )
        return try Pee.publish(metadata: metadata, content: PeeContent(text: text))
    }
}
