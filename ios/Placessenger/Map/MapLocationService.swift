import CoreLocation
import Observation

enum MapLocationStatus: Equatable {
    case inactive
    case locating
    case available(isApproximate: Bool)
    case denied
    case restricted
    case servicesDisabled
    case unavailable
}

@MainActor
protocol MapLocationProviding: AnyObject {
    var status: MapLocationStatus { get }
    var onLocation: ((MapCoordinate, Bool) -> Void)? { get set }
    var onUnavailable: (() -> Void)? { get set }
    func start()
    func stop()
}

@MainActor
@Observable
final class MapLocationService: NSObject, MapLocationProviding {
    private(set) var status: MapLocationStatus = .inactive
    var onLocation: ((MapCoordinate, Bool) -> Void)?
    var onUnavailable: (() -> Void)?

    private let manager = CLLocationManager()
    private var active = false
    private var startedAt = Date()
    private var authorizationRequested = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func start() {
        guard !active else { return }
        active = true
        startedAt = Date()
        updateAuthorization()
    }

    func stop() {
        guard active else { return }
        active = false
        manager.stopUpdatingLocation()
        authorizationRequested = false
        status = .inactive
        onUnavailable?()
    }

    private func updateAuthorization() {
        guard active else { return }
        guard CLLocationManager.locationServicesEnabled() else {
            manager.stopUpdatingLocation()
            status = .servicesDisabled
            onUnavailable?()
            return
        }

        switch manager.authorizationStatus {
        case .notDetermined:
            status = .locating
            if !authorizationRequested {
                authorizationRequested = true
                manager.requestWhenInUseAuthorization()
            }
        case .authorizedWhenInUse, .authorizedAlways:
            authorizationRequested = false
            status = .locating
            manager.startUpdatingLocation()
        case .denied:
            manager.stopUpdatingLocation()
            status = .denied
            onUnavailable?()
        case .restricted:
            manager.stopUpdatingLocation()
            status = .restricted
            onUnavailable?()
        @unknown default:
            manager.stopUpdatingLocation()
            status = .unavailable
            onUnavailable?()
        }
    }
}

extension MapLocationService: @preconcurrency CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if active {
            onUnavailable?()
        }
        updateAuthorization()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard active else { return }
        guard let location = locations.last, location.timestamp <= Date(),
              location.horizontalAccuracy.isFinite, location.horizontalAccuracy >= 0,
              let coordinate = MapCoordinate(
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude
              ) else {
            status = .unavailable
            onUnavailable?()
            return
        }
        guard location.timestamp >= startedAt else { return }
        let isApproximate = manager.accuracyAuthorization == .reducedAccuracy
        status = .available(isApproximate: isApproximate)
        onLocation?(coordinate, isApproximate)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        guard active else { return }
        if let locationError = error as? CLError, locationError.code == .denied {
            if manager.authorizationStatus == .denied || manager.authorizationStatus == .restricted
                || !CLLocationManager.locationServicesEnabled() {
                updateAuthorization()
            } else {
                manager.stopUpdatingLocation()
                status = .unavailable
                onUnavailable?()
            }
        } else {
            status = .unavailable
            onUnavailable?()
        }
    }
}
