import Foundation

public enum LocationAuthorizationStatus: Sendable, Equatable {
    case notDetermined
    case authorizedWhenInUse
    case authorizedAlways
    case denied
    case restricted
}

public enum LocationAccuracyAuthorization: Sendable, Equatable {
    case full
    case reduced
}

public struct LocationMeasurement: Sendable, Equatable {
    public let latitude: Double
    public let longitude: Double
    public let capturedAt: Date
    public let horizontalAccuracyMeters: Double

    public init(
        latitude: Double,
        longitude: Double,
        capturedAt: Date,
        horizontalAccuracyMeters: Double
    ) {
        self.latitude = latitude
        self.longitude = longitude
        self.capturedAt = capturedAt
        self.horizontalAccuracyMeters = horizontalAccuracyMeters
    }
}

public enum LocationProviderEvent: Sendable {
    case authorizationChanged
    case location(LocationMeasurement)
    case failure(LocationProviderFailure)
}

public enum LocationProviderFailure: Sendable {
    case locationUnavailable
    case denied
    case technical
}

@MainActor
public protocol LocationFixProviding: AnyObject {
    var locationServicesEnabled: Bool { get }
    var authorizationStatus: LocationAuthorizationStatus { get }
    var accuracyAuthorization: LocationAccuracyAuthorization { get }
    var eventHandler: (@MainActor (LocationProviderEvent) -> Void)? { get set }

    func requestWhenInUseAuthorization()
    func requestLocation(desiredAccuracyMeters: Double)
    func stop()
}
