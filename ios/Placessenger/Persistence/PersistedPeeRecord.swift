import Foundation
#if SWIFT_PACKAGE
import PeeDomain
#endif
import SwiftData

@Model
final class PersistedPeeRecord {
    var peeID: UUID
    var authorID: UUID
    var latitude: Double
    var longitude: Double
    var locationCapturedAt: Date
    var horizontalAccuracyMeters: Double
    var publishedAt: Date
    var title: String?
    var text: String
    var authorControlState: String
    var revokedAt: Date?
    var replicaSource: String
    var storedAt: Date

    init(replica: LocalPeeReplica) {
        let pee = replica.pee
        peeID = pee.id.rawValue
        authorID = pee.metadata.authorID.rawValue
        latitude = pee.metadata.origin.latitude
        longitude = pee.metadata.origin.longitude
        locationCapturedAt = pee.metadata.origin.capturedAt
        horizontalAccuracyMeters = pee.metadata.origin.horizontalAccuracyMeters
        publishedAt = pee.metadata.publishedAt
        title = pee.metadata.title
        text = pee.content.text
        switch pee.authorControlState {
        case .published:
            authorControlState = "published"
            revokedAt = nil
        case let .revoked(at):
            authorControlState = "revoked"
            revokedAt = at
        }
        switch replica.source {
        case .authorOriginal:
            replicaSource = "authorOriginal"
        case .intentionalRetrieval:
            replicaSource = "intentionalRetrieval"
        }
        storedAt = replica.storedAt
    }
}

enum PeePersistenceSchemaV1: VersionedSchema {
    static var versionIdentifier = Schema.Version(1, 0, 0)
    static var models: [any PersistentModel.Type] { [PersistedPeeRecord.self] }
}

enum PeePersistenceMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [PeePersistenceSchemaV1.self] }
    static var stages: [MigrationStage] { [] }
}
