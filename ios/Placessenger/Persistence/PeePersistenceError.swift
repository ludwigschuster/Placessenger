import Foundation

public enum PeePersistenceError: Error {
    case applicationSupportUnavailable
    case initializationFailed(Error)
    case readFailed(Error)
    case writeFailed(Error)
    case backupExclusionFailed(Error)
    case invalidStoredRecord(Error)
    case duplicateStoredIdentity
    case immutableDataConflict
    case replicaSourceConflict
    case conflictingControlState
    case revokedPeeCannotBeReactivated
    case symbolicLinkInSensitiveStore
}

extension PeePersistenceError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .applicationSupportUnavailable:
            "The application support directory is unavailable."
        case .initializationFailed:
            "The local Pee store could not be initialized."
        case .readFailed:
            "Local Pee data could not be read."
        case .writeFailed:
            "Local Pee data could not be written."
        case .backupExclusionFailed:
            "The local Pee store could not be excluded from backups."
        case .invalidStoredRecord:
            "A stored Pee record is invalid."
        case .duplicateStoredIdentity:
            "Multiple stored records share the same Pee identity."
        case .immutableDataConflict:
            "A stored Pee cannot be changed after publication."
        case .replicaSourceConflict:
            "The stored Pee has a different replica source."
        case .conflictingControlState:
            "The stored Pee has a conflicting author-control state."
        case .revokedPeeCannotBeReactivated:
            "A revoked Pee cannot be reactivated."
        case .symbolicLinkInSensitiveStore:
            "The sensitive Pee store contains an unsupported symbolic link."
        }
    }
}
