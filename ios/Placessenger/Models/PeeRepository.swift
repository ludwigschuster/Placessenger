@MainActor
public protocol PeeRepository {
    func save(_ replica: LocalPeeReplica) throws
    func find(peeID: PeeID) throws -> LocalPeeReplica?
    func all() throws -> [LocalPeeReplica]
}
