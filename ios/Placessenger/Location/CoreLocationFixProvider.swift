#if os(iOS)
import CoreLocation
import Foundation

@MainActor
public final class CoreLocationFixProvider: NSObject, LocationFixProviding {
    private let manager: CLLocationManager

    public var eventHandler: (@MainActor (LocationProviderEvent) -> Void)?

    public var locationServicesEnabled: Bool {
        CLLocationManager.locationServicesEnabled()
    }

    public var authorizationStatus: LocationAuthorizationStatus {
        switch manager.authorizationStatus {
        case .notDetermined:
            .notDetermined
        case .restricted:
            .restricted
        case .denied:
            .denied
        case .authorizedWhenInUse:
            .authorizedWhenInUse
        case .authorizedAlways:
            .authorizedAlways
        @unknown default:
            .restricted
        }
    }

    public var accuracyAuthorization: LocationAccuracyAuthorization {
        switch manager.accuracyAuthorization {
        case .fullAccuracy:
            .full
        case .reducedAccuracy:
            .reduced
        @unknown default:
            .reduced
        }
    }

    public init(manager: CLLocationManager = CLLocationManager()) {
        self.manager = manager
        super.init()
        manager.delegate = self
    }

    public func requestWhenInUseAuthorization() {
        manager.requestWhenInUseAuthorization()
    }

    public func requestLocation(desiredAccuracyMeters: Double) {
        manager.desiredAccuracy = desiredAccuracyMeters
        manager.requestLocation()
    }

    public func stop() {
        manager.stopUpdatingLocation()
    }
}

extension CoreLocationFixProvider: CLLocationManagerDelegate {
    public func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        eventHandler?(.authorizationChanged)
    }

    public func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else {
            eventHandler?(.failure(.locationUnavailable))
            return
        }

        eventHandler?(
            .location(
                LocationMeasurement(
                    latitude: location.coordinate.latitude,
                    longitude: location.coordinate.longitude,
                    capturedAt: location.timestamp,
                    horizontalAccuracyMeters: location.horizontalAccuracy
                )
            )
        )
    }

    public func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        guard let locationError = error as? CLError else {
            eventHandler?(.failure(.technical))
            return
        }

        switch locationError.code {
        case .locationUnknown:
            eventHandler?(.failure(.locationUnavailable))
        case .denied:
            eventHandler?(.failure(.denied))
        default:
            eventHandler?(.failure(.technical))
        }
    }
}
#endif
