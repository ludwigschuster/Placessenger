import Foundation
#if SWIFT_PACKAGE
import PeeApplication
import PeeDomain
#endif

public enum PendingCreationStoreError: Error {
    case invalidRecord
    case conflictingRecord
}

@MainActor
public final class LocalPendingCreationStore: PendingCreationStore {
    private let directoryURL: URL
    private let fileManager: FileManager
    private let backupExclusionManager: BackupExclusionManager

    public init(directoryURL: URL, fileManager: FileManager = .default) {
        self.directoryURL = directoryURL.standardizedFileURL
        self.fileManager = fileManager
        self.backupExclusionManager = BackupExclusionManager(
            directoryURL: self.directoryURL,
            fileManager: fileManager
        )
    }

    public func load() throws -> PeeID? {
        try backupExclusionManager.prepareDirectory()
        let url = directoryURL.appendingPathComponent("PendingCreation")
        guard fileManager.fileExists(atPath: url.path) else { return nil }
        let data = try Data(contentsOf: url)
        guard let string = String(data: data, encoding: .utf8),
              let uuid = UUID(uuidString: string) else {
            throw PendingCreationStoreError.invalidRecord
        }
        return PeeID(rawValue: uuid)
    }

    public func begin(_ id: PeeID) throws {
        if let existing = try load() {
            guard existing == id else { throw PendingCreationStoreError.conflictingRecord }
            return
        }
        let url = directoryURL.appendingPathComponent("PendingCreation")
        try Data(id.rawValue.uuidString.utf8).write(to: url, options: .atomic)
        try backupExclusionManager.refresh()
    }

    public func clear() throws {
        try backupExclusionManager.refresh()
        let url = directoryURL.appendingPathComponent("PendingCreation")
        if fileManager.fileExists(atPath: url.path) {
            try fileManager.removeItem(at: url)
        }
    }
}
