import Foundation
#if SWIFT_PACKAGE
import PeeDomain
#endif

public enum LocalAuthorIdentityError: Error {
    case invalidIdentity
    case conflictingAuthors
}

@MainActor
public final class LocalAuthorIdentityStore {
    private let directoryURL: URL
    private let backupExclusionManager: BackupExclusionManager
    private let fileManager: FileManager

    public init(directoryURL: URL, fileManager: FileManager = .default) {
        self.directoryURL = directoryURL.standardizedFileURL
        self.fileManager = fileManager
        self.backupExclusionManager = BackupExclusionManager(
            directoryURL: self.directoryURL,
            fileManager: fileManager
        )
    }

    public func loadOrCreate(existingReplicas: [LocalPeeReplica]) throws -> AuthorID {
        try backupExclusionManager.prepareDirectory()
        let identityURL = directoryURL.appendingPathComponent("AuthorID")
        let existingAuthors = Set(existingReplicas.compactMap {
            $0.source == .authorOriginal ? $0.pee.metadata.authorID : nil
        })
        guard existingAuthors.count <= 1 else {
            throw LocalAuthorIdentityError.conflictingAuthors
        }

        if fileManager.fileExists(atPath: identityURL.path) {
            let data = try Data(contentsOf: identityURL)
            guard let value = String(data: data, encoding: .utf8),
                  let uuid = UUID(uuidString: value) else {
                throw LocalAuthorIdentityError.invalidIdentity
            }
            let identity = AuthorID(rawValue: uuid)
            guard existingAuthors.isEmpty || existingAuthors.contains(identity) else {
                throw LocalAuthorIdentityError.conflictingAuthors
            }
            return identity
        }

        let identity = existingAuthors.first ?? AuthorID()
        try Data(identity.rawValue.uuidString.utf8).write(to: identityURL, options: .atomic)
        try backupExclusionManager.refresh()
        return identity
    }
}
