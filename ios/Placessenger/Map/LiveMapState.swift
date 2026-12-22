import Foundation
#if SWIFT_PACKAGE
import PeeDomain
#endif

public struct MapCoordinate: Equatable, Sendable {
    public let latitude: Double
    public let longitude: Double

    public init?(latitude: Double, longitude: Double) {
        guard latitude.isFinite, (-90.0...90.0).contains(latitude),
              longitude.isFinite, (-180.0...180.0).contains(longitude) else {
            return nil
        }
        self.latitude = latitude
        self.longitude = longitude
    }
}

public struct LocalMapMarker: Identifiable, Equatable, Sendable {
    public let id: PeeID
    public let coordinate: MapCoordinate
    public let title: String?

    public static func from(_ replicas: [LocalPeeReplica]) -> [LocalMapMarker] {
        replicas.compactMap { replica in
            guard replica.source == .authorOriginal,
                  case .published = replica.pee.authorControlState,
                  let coordinate = MapCoordinate(
                    latitude: replica.pee.metadata.origin.latitude,
                    longitude: replica.pee.metadata.origin.longitude
                  ) else {
                return nil
            }
            return LocalMapMarker(
                id: replica.peeID,
                coordinate: coordinate,
                title: replica.pee.metadata.title
            )
        }
    }
}

public struct LiveMapState {
    public private(set) var currentLocation: MapCoordinate?
    public private(set) var isApproximate = false
    private var hasCentered = false
    private var hasUserMovedMap = false

    public init() {}

    public mutating func receiveLocation(
        _ location: MapCoordinate,
        isApproximate: Bool
    ) -> MapCoordinate? {
        currentLocation = location
        self.isApproximate = isApproximate
        guard !hasCentered, !hasUserMovedMap else { return nil }
        hasCentered = true
        return location
    }

    public mutating func locationUnavailable() {
        currentLocation = nil
        isApproximate = false
        if !hasUserMovedMap {
            hasCentered = false
        }
    }

    public mutating func userMovedMap() {
        hasUserMovedMap = true
    }

    public mutating func recenter() -> MapCoordinate? {
        guard let currentLocation else { return nil }
        hasCentered = true
        return currentLocation
    }
}

@MainActor
public final class LocalMapRepository {
    private let repository: PeeRepository

    public init(repository: PeeRepository) {
        self.repository = repository
    }

    public func markers() throws -> [LocalMapMarker] {
        LocalMapMarker.from(try repository.all())
    }
}
