#if SWIFT_PACKAGE
import PeeDomain
#endif
import Foundation

public enum LocationFixAcquisitionError: Error, Equatable {
    case permissionDenied
    case permissionRestricted
    case authorizationNotGranted
    case reducedAccuracy
    case locationServicesDisabled
    case insufficientAccuracy
    case staleFix
    case invalidMeasurement
    case timedOut
    case cancelled
    case requestAlreadyInProgress
    case technicalFailure
}

@MainActor
public final class LocationFixService {
    private let provider: LocationFixProviding
    private let policy: PeeLocationPolicy
    private let timeoutScheduler: LocationTimeoutScheduling
    private let now: @MainActor () -> Date

    private var continuation: CheckedContinuation<GeoLocation, Error>?
    private var activeRequestID: UUID?
    private var timeoutTask: (any LocationScheduledTask)?
    private var isLocationRequestPending = false
    private var didRequestAuthorization = false
    private var lastMeasurementError: LocationFixAcquisitionError?

    public init(
        provider: LocationFixProviding,
        policy: PeeLocationPolicy? = nil,
        timeoutScheduler: LocationTimeoutScheduling? = nil,
        now: @escaping @MainActor () -> Date = { .now }
    ) {
        self.provider = provider
        self.policy = policy ?? .prototype
        self.timeoutScheduler = timeoutScheduler ?? TaskLocationTimeoutScheduler()
        self.now = now
    }

    public func requestFix() async throws -> GeoLocation {
        guard continuation == nil else {
            throw LocationFixAcquisitionError.requestAlreadyInProgress
        }

        didRequestAuthorization = false
        lastMeasurementError = nil
        let requestID = UUID()

        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<GeoLocation, Error>) in
                guard !Task.isCancelled else {
                    continuation.resume(throwing: LocationFixAcquisitionError.cancelled)
                    return
                }

                self.continuation = continuation
                activeRequestID = requestID
                provider.eventHandler = { [weak self] event in
                    self?.receive(event)
                }
                timeoutTask = timeoutScheduler.schedule(
                    after: policy.maximumAcquisitionWait
                ) { [weak self] in
                    self?.handleTimeout()
                }
                evaluateAuthorization()
            }
        } onCancel: {
            Task { @MainActor [weak self] in
                guard let self, self.activeRequestID == requestID else { return }
                self.finish(.failure(LocationFixAcquisitionError.cancelled))
            }
        }
    }

    private func evaluateAuthorization() {
        guard continuation != nil else { return }

        guard provider.locationServicesEnabled else {
            finish(.failure(LocationFixAcquisitionError.locationServicesDisabled))
            return
        }

        switch provider.authorizationStatus {
        case .notDetermined:
            guard !didRequestAuthorization else { return }
            didRequestAuthorization = true
            provider.requestWhenInUseAuthorization()
        case .denied:
            finish(.failure(LocationFixAcquisitionError.permissionDenied))
        case .restricted:
            finish(.failure(LocationFixAcquisitionError.permissionRestricted))
        case .authorizedWhenInUse, .authorizedAlways:
            guard provider.accuracyAuthorization == .full else {
                finish(.failure(LocationFixAcquisitionError.reducedAccuracy))
                return
            }
            requestLocationIfNeeded()
        }
    }

    private func requestLocationIfNeeded() {
        guard continuation != nil, !isLocationRequestPending else { return }
        isLocationRequestPending = true
        provider.requestLocation(
            desiredAccuracyMeters: policy.preferredHorizontalAccuracyMeters
        )
    }

    private func receive(_ event: LocationProviderEvent) {
        guard continuation != nil else { return }

        switch event {
        case .authorizationChanged:
            evaluateAuthorization()
        case let .location(measurement):
            isLocationRequestPending = false
            receive(measurement)
        case let .failure(failure):
            isLocationRequestPending = false
            receive(failure)
        }
    }

    private func receive(_ measurement: LocationMeasurement) {
        do {
            let location = try GeoLocation(
                latitude: measurement.latitude,
                longitude: measurement.longitude,
                capturedAt: measurement.capturedAt,
                horizontalAccuracyMeters: measurement.horizontalAccuracyMeters
            )
            try policy.validate(location, at: now())
            finish(.success(location))
        } catch let error as PeeDomainError {
            switch error {
            case .locationAccuracyExceedsLimit:
                lastMeasurementError = .insufficientAccuracy
            case .locationFixTooOld:
                lastMeasurementError = .staleFix
            default:
                lastMeasurementError = .invalidMeasurement
            }
            requestLocationIfNeeded()
        } catch {
            lastMeasurementError = .invalidMeasurement
            requestLocationIfNeeded()
        }
    }

    private func receive(_ failure: LocationProviderFailure) {
        switch failure {
        case .locationUnavailable:
            requestLocationIfNeeded()
        case .denied:
            if !provider.locationServicesEnabled {
                finish(.failure(LocationFixAcquisitionError.locationServicesDisabled))
                return
            }
            switch provider.authorizationStatus {
            case .restricted:
                finish(.failure(LocationFixAcquisitionError.permissionRestricted))
            case .denied, .notDetermined, .authorizedWhenInUse, .authorizedAlways:
                finish(.failure(LocationFixAcquisitionError.permissionDenied))
            }
        case .technical:
            finish(.failure(LocationFixAcquisitionError.technicalFailure))
        }
    }

    private func handleTimeout() {
        guard continuation != nil else { return }

        if provider.authorizationStatus == .notDetermined {
            finish(.failure(LocationFixAcquisitionError.authorizationNotGranted))
        } else if let lastMeasurementError {
            finish(.failure(lastMeasurementError))
        } else {
            finish(.failure(LocationFixAcquisitionError.timedOut))
        }
    }

    private func finish(_ result: Result<GeoLocation, Error>) {
        guard let continuation else { return }

        self.continuation = nil
        activeRequestID = nil
        timeoutTask?.cancel()
        timeoutTask = nil
        isLocationRequestPending = false
        provider.eventHandler = nil
        provider.stop()
        continuation.resume(with: result)
    }
}
