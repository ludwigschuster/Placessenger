import Foundation

public struct PeeID: Hashable, Identifiable, Sendable {
    public let rawValue: UUID

    public var id: UUID { rawValue }

    public init(rawValue: UUID = UUID()) {
        self.rawValue = rawValue
    }
}

public struct AuthorID: Hashable, Identifiable, Sendable {
    public let rawValue: UUID

    public var id: UUID { rawValue }

    public init(rawValue: UUID = UUID()) {
        self.rawValue = rawValue
    }
}

public struct GeoLocation: Hashable, Sendable {
    public let latitude: Double
    public let longitude: Double
    public let capturedAt: Date
    public let horizontalAccuracyMeters: Double

    public init(
        latitude: Double,
        longitude: Double,
        capturedAt: Date,
        horizontalAccuracyMeters: Double
    ) throws {
        guard latitude.isFinite, (-90.0...90.0).contains(latitude) else {
            throw PeeDomainError.invalidLatitude
        }
        guard longitude.isFinite, (-180.0...180.0).contains(longitude) else {
            throw PeeDomainError.invalidLongitude
        }
        guard horizontalAccuracyMeters.isFinite, horizontalAccuracyMeters >= 0 else {
            throw PeeDomainError.invalidLocationAccuracy
        }
        guard capturedAt.timeIntervalSince1970.isFinite else {
            throw PeeDomainError.invalidLocationTimestamp
        }

        self.latitude = latitude
        self.longitude = longitude
        self.capturedAt = capturedAt
        self.horizontalAccuracyMeters = horizontalAccuracyMeters
    }
}

public struct PeeLocationPolicy: Hashable, Sendable {
    public static let prototype = PeeLocationPolicy()

    public let preferredHorizontalAccuracyMeters = 5.0
    public let maximumHorizontalAccuracyMeters = 25.0
    public let maximumFixAge: TimeInterval = 10
    public let maximumAcquisitionWait: TimeInterval = 20

    private init() {}

    public func validate(_ location: GeoLocation, at publicationDate: Date) throws {
        let fixAge = publicationDate.timeIntervalSince(location.capturedAt)

        guard fixAge >= 0 else {
            throw PeeDomainError.locationCapturedAfterPublication
        }
        guard fixAge <= maximumFixAge else {
            throw PeeDomainError.locationFixTooOld
        }
        guard location.horizontalAccuracyMeters <= maximumHorizontalAccuracyMeters else {
            throw PeeDomainError.locationAccuracyExceedsLimit
        }
    }
}

public struct PeeMetadata: Hashable, Sendable {
    public let id: PeeID
    public let authorID: AuthorID
    public let origin: GeoLocation
    public let publishedAt: Date
    public let title: String?

    public init(
        id: PeeID = PeeID(),
        authorID: AuthorID,
        origin: GeoLocation,
        publishedAt: Date,
        title: String?
    ) {
        let trimmedTitle = title?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.id = id
        self.authorID = authorID
        self.origin = origin
        self.publishedAt = publishedAt
        self.title = trimmedTitle?.isEmpty == false ? trimmedTitle : nil
    }
}

public struct PeeContent: Hashable, Sendable {
    public let text: String

    public init(text: String) throws {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else {
            throw PeeDomainError.emptyText
        }
        self.text = trimmedText
    }
}

public enum PeeAuthorControlState: Hashable, Sendable {
    case published
    case revoked(at: Date)
}

public enum PeeDomainError: Error, Equatable {
    case invalidLatitude
    case invalidLongitude
    case invalidLocationAccuracy
    case invalidLocationTimestamp
    case emptyText
    case locationCapturedAfterPublication
    case locationFixTooOld
    case locationAccuracyExceedsLimit
    case unauthorizedRevocation
    case alreadyRevoked
    case revocationBeforePublication
    case replicaStoredBeforePublication
}

public struct Pee: Hashable, Identifiable, Sendable {
    public let metadata: PeeMetadata
    public let content: PeeContent
    public let authorControlState: PeeAuthorControlState

    public var id: PeeID { metadata.id }

    private init(
        metadata: PeeMetadata,
        content: PeeContent,
        authorControlState: PeeAuthorControlState
    ) {
        self.metadata = metadata
        self.content = content
        self.authorControlState = authorControlState
    }

    public static func publish(
        metadata: PeeMetadata,
        content: PeeContent,
        locationPolicy: PeeLocationPolicy = .prototype
    ) throws -> Pee {
        try locationPolicy.validate(metadata.origin, at: metadata.publishedAt)

        return Pee(
            metadata: metadata,
            content: content,
            authorControlState: .published
        )
    }

    public static func restore(
        metadata: PeeMetadata,
        content: PeeContent,
        authorControlState: PeeAuthorControlState
    ) throws -> Pee {
        if case let .revoked(at) = authorControlState, at < metadata.publishedAt {
            throw PeeDomainError.revocationBeforePublication
        }

        return Pee(
            metadata: metadata,
            content: content,
            authorControlState: authorControlState
        )
    }

    public func revoked(by authorID: AuthorID, at date: Date) throws -> Pee {
        guard metadata.authorID == authorID else {
            throw PeeDomainError.unauthorizedRevocation
        }
        guard case .published = authorControlState else {
            throw PeeDomainError.alreadyRevoked
        }
        guard date >= metadata.publishedAt else {
            throw PeeDomainError.revocationBeforePublication
        }

        return Pee(
            metadata: metadata,
            content: content,
            authorControlState: .revoked(at: date)
        )
    }
}

public enum PeeReplicaSource: Hashable, Sendable {
    case authorOriginal
    case intentionalRetrieval
}

public struct LocalPeeReplica: Hashable, Sendable {
    public let pee: Pee
    public let source: PeeReplicaSource
    public let storedAt: Date

    public var peeID: PeeID { pee.id }

    public init(pee: Pee, source: PeeReplicaSource, storedAt: Date) throws {
        guard storedAt >= pee.metadata.publishedAt else {
            throw PeeDomainError.replicaStoredBeforePublication
        }

        self.pee = pee
        self.source = source
        self.storedAt = storedAt
    }
}
