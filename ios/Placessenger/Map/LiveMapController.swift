import Foundation
import Observation
import SwiftData
#if SWIFT_PACKAGE
import PeeDomain
#endif

struct MapCameraRequest: Equatable {
    let id = UUID()
    let coordinate: MapCoordinate
}

@MainActor
@Observable
final class LiveMapController {
    private(set) var state = LiveMapState()
    private(set) var markers: [LocalMapMarker] = []
    private(set) var cameraRequest: MapCameraRequest?
    private(set) var repositoryError = false
    var mapLoadFailed = false
    var selectedPeeID: PeeID?

    let location: any MapLocationProviding
    private let repositoryFactory: @MainActor () throws -> any PeeRepository
    private var repository: LocalMapRepository?
    private var changesObserver: NSObjectProtocol?
    private var active = false

    init(
        location: any MapLocationProviding,
        repositoryFactory: @escaping @MainActor () throws -> any PeeRepository
    ) {
        self.location = location
        self.repositoryFactory = repositoryFactory
        location.onLocation = { [weak self] coordinate, isApproximate in
            guard let self else { return }
            if let center = self.state.receiveLocation(coordinate, isApproximate: isApproximate) {
                self.cameraRequest = MapCameraRequest(coordinate: center)
            }
        }
        location.onUnavailable = { [weak self] in
            self?.state.locationUnavailable()
            self?.cameraRequest = nil
        }
    }

    func start() {
        guard !active else { return }
        active = true
        refresh()
        changesObserver = NotificationCenter.default.addObserver(
            forName: ModelContext.didSave,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor [weak self] in
                guard self?.active == true else { return }
                self?.refresh()
            }
        }
        location.start()
    }

    func stop() {
        guard active else { return }
        active = false
        if let changesObserver {
            NotificationCenter.default.removeObserver(changesObserver)
            self.changesObserver = nil
        }
        location.stop()
    }

    func refresh() {
        do {
            let currentRepository: LocalMapRepository
            if let repository {
                currentRepository = repository
            } else {
                currentRepository = LocalMapRepository(repository: try repositoryFactory())
                repository = currentRepository
            }
            markers = try currentRepository.markers()
            repositoryError = false
        } catch {
            markers = []
            repositoryError = true
        }
    }

    func userMovedMap() {
        state.userMovedMap()
    }

    func recenter() {
        if let coordinate = state.recenter() {
            cameraRequest = MapCameraRequest(coordinate: coordinate)
        }
    }
}
