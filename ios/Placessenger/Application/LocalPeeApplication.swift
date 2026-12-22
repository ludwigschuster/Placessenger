import Foundation
import Observation
#if SWIFT_PACKAGE
import PeeDomain
import PeeLocation
#endif

@MainActor
protocol PeeLocationAcquiring {
    func requestFix() async throws -> GeoLocation
}

extension LocationFixService: PeeLocationAcquiring {}

enum LocalPeeApplicationError: Error {
    case notFound
    case notAnAuthorOriginal
    case revoked
    case pendingPeeConflict
}

@MainActor
@Observable
final class LocalPeeApplication {
    private let repositoryFactory: @MainActor () throws -> any PeeRepository
    private let identityFactory: @MainActor (any PeeRepository) throws -> AuthorID
    private let pendingStoreFactory: @MainActor () throws -> any PendingCreationStore
    private var cachedRepository: (any PeeRepository)?
    private var cachedVisibleRepository: (any PeeRepository)?
    private var pendingStore: (any PendingCreationStore)?
    private var cachedAuthorID: AuthorID?

    private(set) var ownReplicas: [LocalPeeReplica] = []
    private(set) var loadFailed = false
    private(set) var pendingPeeID: PeeID?

    init(
        repositoryFactory: @escaping @MainActor () throws -> any PeeRepository,
        identityFactory: @escaping @MainActor (any PeeRepository) throws -> AuthorID,
        pendingStoreFactory: @escaping @MainActor () throws -> any PendingCreationStore
    ) {
        self.repositoryFactory = repositoryFactory
        self.identityFactory = identityFactory
        self.pendingStoreFactory = pendingStoreFactory
    }

    func repository() throws -> any PeeRepository {
        if let cachedVisibleRepository { return cachedVisibleRepository }
        let visible = VisiblePeeRepository(base: try rawRepository()) { [weak self] in
            self?.pendingPeeID
        }
        cachedVisibleRepository = visible
        return visible
    }

    private func rawRepository() throws -> any PeeRepository {
        if let cachedRepository { return cachedRepository }
        let repository = try repositoryFactory()
        let pendingStore = try pendingStoreFactory()
        let pendingID = try pendingStore.load()
        self.pendingStore = pendingStore
        pendingPeeID = pendingID
        cachedRepository = repository
        return repository
    }

    func authorID() throws -> AuthorID {
        if let cachedAuthorID { return cachedAuthorID }
        let identity = try identityFactory(rawRepository())
        cachedAuthorID = identity
        return identity
    }

    func refresh() {
        do {
            ownReplicas = try repository().all().filter { $0.source == .authorOriginal }
            loadFailed = false
        } catch {
            ownReplicas = []
            loadFailed = true
        }
    }

    func saveCreation(_ replica: LocalPeeReplica) throws {
        let repository = try rawRepository()
        guard pendingPeeID == nil || pendingPeeID == replica.peeID else {
            throw LocalPeeApplicationError.pendingPeeConflict
        }
        pendingPeeID = replica.peeID
        do {
            guard let pendingStore else { throw LocalPeeApplicationError.pendingPeeConflict }
            try pendingStore.begin(replica.peeID)
            try repository.save(replica)
            let replicas = try repository.all()
            try pendingStore.clear()
            pendingPeeID = nil
            ownReplicas = replicas.filter { $0.source == .authorOriginal }
            loadFailed = false
        } catch {
            ownReplicas = []
            loadFailed = true
            throw error
        }
    }

    func resolvePendingCreation() throws -> Bool {
        let repository = try rawRepository()
        guard let id = pendingPeeID, let pendingStore else { return false }
        try pendingStore.begin(id)
        let replica = try repository.find(peeID: id)
        if let replica {
            guard replica.source == .authorOriginal, case .published = replica.pee.authorControlState else {
                throw LocalPeeApplicationError.pendingPeeConflict
            }
            try repository.save(replica)
        }
        let replicas = try repository.all()
        try pendingStore.clear()
        pendingPeeID = nil
        ownReplicas = replicas.filter { $0.source == .authorOriginal }
        loadFailed = false
        return replica != nil
    }

    func read(_ peeID: PeeID) throws -> Pee {
        guard let replica = try repository().find(peeID: peeID) else {
            throw LocalPeeApplicationError.notFound
        }
        guard replica.source == .authorOriginal else {
            throw LocalPeeApplicationError.notAnAuthorOriginal
        }
        guard case .published = replica.pee.authorControlState else {
            throw LocalPeeApplicationError.revoked
        }
        return replica.pee
    }

    func revoke(_ peeID: PeeID, at date: Date = .now) throws {
        guard let replica = try repository().find(peeID: peeID) else {
            throw LocalPeeApplicationError.notFound
        }
        guard replica.source == .authorOriginal else {
            throw LocalPeeApplicationError.notAnAuthorOriginal
        }
        let revoked = try replica.pee.revoked(by: authorID(), at: date)
        let updated = try LocalPeeReplica(
            pee: revoked,
            source: replica.source,
            storedAt: replica.storedAt
        )
        do {
            try rawRepository().save(updated)
            ownReplicas = try repository().all().filter { $0.source == .authorOriginal }
            loadFailed = false
        } catch {
            ownReplicas = []
            loadFailed = true
            throw error
        }
    }
}

@MainActor
private final class VisiblePeeRepository: PeeRepository {
    private let base: any PeeRepository
    private let pendingID: @MainActor () -> PeeID?

    init(base: any PeeRepository, pendingID: @escaping @MainActor () -> PeeID?) {
        self.base = base
        self.pendingID = pendingID
    }

    func save(_ replica: LocalPeeReplica) throws {
        guard replica.peeID != pendingID() else {
            throw LocalPeeApplicationError.pendingPeeConflict
        }
        try base.save(replica)
    }

    func find(peeID: PeeID) throws -> LocalPeeReplica? {
        guard peeID != pendingID() else { return nil }
        return try base.find(peeID: peeID)
    }

    func all() throws -> [LocalPeeReplica] {
        try base.all().filter { $0.peeID != pendingID() }
    }
}
