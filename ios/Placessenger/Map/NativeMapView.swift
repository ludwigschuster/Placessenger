import MapKit
import SwiftUI

struct NativeMapView: UIViewRepresentable {
    let controller: LiveMapController

    func makeCoordinator() -> Coordinator {
        Coordinator(controller: controller)
    }

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate = context.coordinator
        map.mapType = .standard
        map.setRegion(
            MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
                span: MKCoordinateSpan(latitudeDelta: 150, longitudeDelta: 300)
            ),
            animated: false
        )
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        context.coordinator.update(
            map: map,
            markers: controller.markers,
            location: controller.state.currentLocation,
            isApproximate: controller.state.isApproximate,
            cameraRequest: controller.cameraRequest
        )
    }

    static func dismantleUIView(_ map: MKMapView, coordinator: Coordinator) {
        map.delegate = nil
    }

    @MainActor
    final class Coordinator: NSObject, MKMapViewDelegate {
        private let controller: LiveMapController
        private var markers: [PeeID: PeeAnnotation] = [:]
        private var userLocation: UserAnnotation?
        private var lastCameraRequestID: UUID?

        init(controller: LiveMapController) {
            self.controller = controller
        }

        func update(
            map: MKMapView,
            markers newMarkers: [LocalMapMarker],
            location: MapCoordinate?,
            isApproximate: Bool,
            cameraRequest: MapCameraRequest?
        ) {
            let currentIDs = Set(newMarkers.map(\.id))
            for id in markers.keys.filter({ !currentIDs.contains($0) }) {
                if let annotation = markers.removeValue(forKey: id) {
                    map.removeAnnotation(annotation)
                }
            }
            for marker in newMarkers {
                let annotation: PeeAnnotation
                if let existing = markers[marker.id] {
                    annotation = existing
                } else {
                    annotation = PeeAnnotation(peeID: marker.id)
                    annotation.coordinate = marker.coordinate.clLocationCoordinate
                    annotation.title = marker.title ?? "Pee ohne Titel"
                    annotation.subtitle = "Lokaler Test-Pee · Gültigkeit ungeprüft"
                    markers[marker.id] = annotation
                    map.addAnnotation(annotation)
                }
            }

            if let location {
                let annotation: UserAnnotation
                if let existing = userLocation {
                    annotation = existing
                } else {
                    annotation = UserAnnotation()
                    annotation.coordinate = location.clLocationCoordinate
                    userLocation = annotation
                    map.addAnnotation(annotation)
                }
                annotation.coordinate = location.clLocationCoordinate
                annotation.title = isApproximate ? "Ungefährer Standort" : "Dein Standort"
            } else if let annotation = userLocation {
                map.removeAnnotation(annotation)
                userLocation = nil
            }

            if let cameraRequest, cameraRequest.id != lastCameraRequestID {
                lastCameraRequestID = cameraRequest.id
                map.setRegion(
                    MKCoordinateRegion(
                        center: cameraRequest.coordinate.clLocationCoordinate,
                        span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
                    ),
                    animated: true
                )
            }
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: any MKAnnotation) -> MKAnnotationView? {
            if annotation is PeeAnnotation {
                let identifier = "local-pee"
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: identifier)
                    ?? PeeAnnotationView(annotation: annotation, reuseIdentifier: identifier)
                view.annotation = annotation
                return view
            }
            if annotation is UserAnnotation {
                let identifier = "current-location"
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: identifier)
                    ?? CurrentLocationAnnotationView(annotation: annotation, reuseIdentifier: identifier)
                view.annotation = annotation
                return view
            }
            return nil
        }

        func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {
            guard let annotation = view.annotation as? PeeAnnotation else { return }
            mapView.deselectAnnotation(annotation, animated: false)
            Task { @MainActor in controller.selectedPeeID = annotation.peeID }
        }

        func mapView(_ mapView: MKMapView, regionWillChangeAnimated animated: Bool) {
            guard hasActiveGesture(in: mapView) else { return }
            Task { @MainActor in controller.userMovedMap() }
        }

        func mapViewDidFinishLoadingMap(_ mapView: MKMapView) {
            Task { @MainActor in controller.mapLoadFailed = false }
        }

        func mapViewDidFailLoadingMap(_ mapView: MKMapView, withError error: any Error) {
            Task { @MainActor in controller.mapLoadFailed = true }
        }

        private func hasActiveGesture(in view: UIView) -> Bool {
            if view.gestureRecognizers?.contains(where: {
                $0.state == .began || $0.state == .changed || $0.state == .recognized
            }) == true {
                return true
            }
            return view.subviews.contains(where: hasActiveGesture(in:))
        }
    }
}

private extension MapCoordinate {
    var clLocationCoordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

private final class PeeAnnotation: MKPointAnnotation {
    let peeID: PeeID

    init(peeID: PeeID) {
        self.peeID = peeID
        super.init()
    }
}
private final class UserAnnotation: MKPointAnnotation {}

private final class PeeAnnotationView: MKAnnotationView {
    private let host = UIHostingController(rootView: PeeMarker(isOwn: true))

    override init(annotation: (any MKAnnotation)?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        frame = CGRect(x: 0, y: 0, width: 48, height: 54)
        centerOffset = CGPoint(x: 0, y: -27)
        canShowCallout = true
        host.view.frame = bounds
        host.view.backgroundColor = .clear
        host.view.isUserInteractionEnabled = false
        addSubview(host.view)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private final class CurrentLocationAnnotationView: MKAnnotationView {
    override init(annotation: (any MKAnnotation)?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        frame = CGRect(x: 0, y: 0, width: 18, height: 18)
        backgroundColor = .systemBlue
        layer.cornerRadius = 9
        layer.borderWidth = 3
        layer.borderColor = UIColor.white.cgColor
        canShowCallout = true
        accessibilityLabel = "Dein Standort"
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
