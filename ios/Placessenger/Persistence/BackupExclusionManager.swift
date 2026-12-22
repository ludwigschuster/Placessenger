import Foundation

struct BackupExclusionManager {
    private let directoryURL: URL
    private let fileManager: FileManager

    init(directoryURL: URL, fileManager: FileManager) {
        self.directoryURL = directoryURL
        self.fileManager = fileManager
    }

    func prepareDirectory() throws {
        do {
            try fileManager.createDirectory(
                at: directoryURL,
                withIntermediateDirectories: true
            )
        } catch {
            throw PeePersistenceError.initializationFailed(error)
        }

        try refresh()
    }

    func refresh() throws {
        do {
            try excludeRecursively(directoryURL)
        } catch let error as PeePersistenceError {
            throw error
        } catch {
            throw PeePersistenceError.backupExclusionFailed(error)
        }
    }

    private func excludeRecursively(_ url: URL) throws {
        let resourceValues = try url.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey])
        guard resourceValues.isSymbolicLink != true else {
            throw PeePersistenceError.symbolicLinkInSensitiveStore
        }

        var excludedValues = URLResourceValues()
        excludedValues.isExcludedFromBackup = true
        var mutableURL = url
        try mutableURL.setResourceValues(excludedValues)

        guard resourceValues.isDirectory == true else { return }

        let children = try fileManager.contentsOfDirectory(
            at: url,
            includingPropertiesForKeys: [.isDirectoryKey, .isSymbolicLinkKey],
            options: []
        )
        for child in children {
            try excludeRecursively(child)
        }
    }
}
