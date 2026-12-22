import Foundation
#if SWIFT_PACKAGE
import PeeDomain
#endif
import SwiftData

@MainActor
public final class SwiftDataPeeRepository: PeeRepository {
    public let directoryURL: URL
    public let storeURL: URL

    private let container: ModelContainer
    private let context: ModelContext
    private let backupExclusionManager: BackupExclusionManager

    public static func applicationStoreDirectory(
        fileManager: FileManager = .default
    ) throws -> URL {
        guard let applicationSupportDirectory = fileManager.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first else {
            throw PeePersistenceError.applicationSupportUnavailable
        }

        return applicationSupportDirectory
            .appendingPathComponent("Placessenger", isDirectory: true)
            .appendingPathComponent("SensitivePees", isDirectory: true)
    }

    public init(directoryURL: URL, fileManager: FileManager = .default) throws {
        let directoryURL = directoryURL.standardizedFileURL
        let storeURL = directoryURL.appendingPathComponent("Pees.store", isDirectory: false)
        let backupExclusionManager = BackupExclusionManager(
            directoryURL: directoryURL,
            fileManager: fileManager
        )
        try backupExclusionManager.prepareDirectory()

        let schema = Schema(versionedSchema: PeePersistenceSchemaV1.self)
        let configuration = ModelConfiguration(
            "PlacessengerPees",
            schema: schema,
            url: storeURL,
            cloudKitDatabase: .none
        )
        let container: ModelContainer
        do {
            container = try ModelContainer(
                for: schema,
                migrationPlan: PeePersistenceMigrationPlan.self,
                configurations: [configuration]
            )
        } catch {
            throw PeePersistenceError.initializationFailed(error)
        }

        self.directoryURL = directoryURL
        self.storeURL = storeURL
        self.backupExclusionManager = backupExclusionManager
        self.container = container
        self.context = ModelContext(container)
        try backupExclusionManager.refresh()
    }

    public func save(_ incomingReplica: LocalPeeReplica) throws {
        try backupExclusionManager.refresh()

        let matchingRecords = try records(for: incomingReplica.peeID)
        guard matchingRecords.count <= 1 else {
            throw PeePersistenceError.duplicateStoredIdentity
        }

        if let existingRecord = matchingRecords.first {
            let existingReplica = try replica(from: existingRecord)
            try apply(incomingReplica, to: existingRecord, matching: existingReplica)
            return
        }

        context.insert(PersistedPeeRecord(replica: incomingReplica))
        try saveContext()
    }

    public func find(peeID: PeeID) throws -> LocalPeeReplica? {
        try backupExclusionManager.refresh()
        let matchingRecords = try records(for: peeID)
        guard matchingRecords.count <= 1 else {
            throw PeePersistenceError.duplicateStoredIdentity
        }

        let result = try matchingRecords.first.map(replica(from:))
        try backupExclusionManager.refresh()
        return result
    }

    public func all() throws -> [LocalPeeReplica] {
        try backupExclusionManager.refresh()
        let records = try fetchRecords()
        var seenIDs = Set<UUID>()
        var replicas: [LocalPeeReplica] = []
        for record in records {
            guard seenIDs.insert(record.peeID).inserted else {
                throw PeePersistenceError.duplicateStoredIdentity
            }
            replicas.append(try replica(from: record))
        }
        try backupExclusionManager.refresh()
        return replicas.sorted {
            $0.pee.metadata.publishedAt > $1.pee.metadata.publishedAt
        }
    }

    private func records(for peeID: PeeID) throws -> [PersistedPeeRecord] {
        try fetchRecords().filter { $0.peeID == peeID.rawValue }
    }

    private func fetchRecords() throws -> [PersistedPeeRecord] {
        do {
            return try context.fetch(FetchDescriptor<PersistedPeeRecord>())
        } catch {
            throw PeePersistenceError.readFailed(error)
        }
    }

    private func replica(from record: PersistedPeeRecord) throws -> LocalPeeReplica {
        let source: PeeReplicaSource
        switch record.replicaSource {
        case "authorOriginal":
            source = .authorOriginal
        case "intentionalRetrieval":
            source = .intentionalRetrieval
        default:
            throw PeePersistenceError.invalidStoredRecord(StoredRecordError.invalidReplicaSource)
        }

        let controlState: PeeAuthorControlState
        switch (record.authorControlState, record.revokedAt) {
        case ("published", nil):
            controlState = .published
        case let ("revoked", revokedAt?):
            controlState = .revoked(at: revokedAt)
        default:
            throw PeePersistenceError.invalidStoredRecord(StoredRecordError.invalidControlState)
        }

        do {
            let location = try GeoLocation(
                latitude: record.latitude,
                longitude: record.longitude,
                capturedAt: record.locationCapturedAt,
                horizontalAccuracyMeters: record.horizontalAccuracyMeters
            )
            let metadata = PeeMetadata(
                id: PeeID(rawValue: record.peeID),
                authorID: AuthorID(rawValue: record.authorID),
                origin: location,
                publishedAt: record.publishedAt,
                title: record.title
            )
            let content = try PeeContent(text: record.text)
            let pee = try Pee.restore(
                metadata: metadata,
                content: content,
                authorControlState: controlState
            )
            return try LocalPeeReplica(pee: pee, source: source, storedAt: record.storedAt)
        } catch {
            throw PeePersistenceError.invalidStoredRecord(error)
        }
    }

    private func apply(
        _ incomingReplica: LocalPeeReplica,
        to record: PersistedPeeRecord,
        matching existingReplica: LocalPeeReplica
    ) throws {
        guard existingReplica.pee.metadata == incomingReplica.pee.metadata,
              existingReplica.pee.content == incomingReplica.pee.content else {
            throw PeePersistenceError.immutableDataConflict
        }
        guard existingReplica.source == incomingReplica.source else {
            throw PeePersistenceError.replicaSourceConflict
        }

        switch (existingReplica.pee.authorControlState, incomingReplica.pee.authorControlState) {
        case (.revoked, .published):
            throw PeePersistenceError.revokedPeeCannotBeReactivated
        case (.published, .revoked(let revokedAt)):
            record.authorControlState = "revoked"
            record.revokedAt = revokedAt
            try saveContext()
        case let (existingState, incomingState) where existingState == incomingState:
            return
        default:
            throw PeePersistenceError.conflictingControlState
        }
    }

    private func saveContext() throws {
        do {
            try context.save()
        } catch {
            context.rollback()
            throw PeePersistenceError.writeFailed(error)
        }
        try backupExclusionManager.refresh()
    }
}

private enum StoredRecordError: Error {
    case invalidReplicaSource
    case invalidControlState
}
