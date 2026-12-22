import Foundation
#if SWIFT_PACKAGE
import PeeDomain
#endif

@MainActor
public final class InMemoryPeeRepository: PeeRepository {
    private var replicas: [PeeID: LocalPeeReplica] = [:]

    public init(initialReplicas: [LocalPeeReplica] = []) throws {
        for replica in initialReplicas {
            try save(replica)
        }
    }

    public func save(_ replica: LocalPeeReplica) throws {
        guard let existing = replicas[replica.peeID] else {
            replicas[replica.peeID] = replica
            return
        }

        guard existing.pee.metadata == replica.pee.metadata,
              existing.pee.content == replica.pee.content else {
            throw PeePersistenceError.immutableDataConflict
        }
        guard existing.source == replica.source else {
            throw PeePersistenceError.replicaSourceConflict
        }

        switch (existing.pee.authorControlState, replica.pee.authorControlState) {
        case (.revoked, .published):
            throw PeePersistenceError.revokedPeeCannotBeReactivated
        case (.published, .revoked):
            replicas[replica.peeID] = replica
        case let (current, incoming) where current == incoming:
            return
        default:
            throw PeePersistenceError.conflictingControlState
        }
    }

    public func find(peeID: PeeID) throws -> LocalPeeReplica? {
        replicas[peeID]
    }

    public func all() throws -> [LocalPeeReplica] {
        replicas.values.sorted {
            $0.pee.metadata.publishedAt > $1.pee.metadata.publishedAt
        }
    }
}
