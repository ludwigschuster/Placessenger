import Foundation
#if SWIFT_PACKAGE
import PeeDomain
#endif

@MainActor
public protocol PendingCreationStore {
    func load() throws -> PeeID?
    func begin(_ id: PeeID) throws
    func clear() throws
}

@MainActor
final class InMemoryPendingCreationStore: PendingCreationStore {
    private var id: PeeID?

    func load() throws -> PeeID? { id }

    func begin(_ id: PeeID) throws {
        guard self.id == nil || self.id == id else {
            throw LocalPeeApplicationError.pendingPeeConflict
        }
        self.id = id
    }

    func clear() throws { id = nil }
}
