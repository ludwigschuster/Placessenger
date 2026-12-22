import XCTest
import PeeDomain
@testable import PeeLocation

@MainActor
final class PeeLocationTests: XCTestCase {
    func testRequestsWhenInUsePermissionOnlyWhenFixIsRequested() async throws {
        let fixture = makeFixture()
        let request = startRequest(using: fixture.service)
        await Task.yield()

        XCTAssertEqual(fixture.provider.authorizationRequestCount, 1)
        XCTAssertEqual(fixture.provider.requestedAccuracyMeters, [])

        fixture.provider.authorizationStatus = .authorizedWhenInUse
        fixture.provider.send(.authorizationChanged)
        XCTAssertEqual(
            fixture.provider.requestedAccuracyMeters,
            [PeeLocationPolicy.prototype.preferredHorizontalAccuracyMeters]
        )

        fixture.provider.send(.location(measurement(
            at: fixture.clock.now.addingTimeInterval(-1),
            accuracy: 10
        )))
        let fix = try await request.value

        XCTAssertEqual(fix.horizontalAccuracyMeters, 10)
        XCTAssertEqual(fixture.provider.stopCount, 1)
    }

    func testAcceptsMaximumPolicyAccuracyAndPassesPreferredAccuracyToProvider() async throws {
        let fixture = makeFixture(authorizationStatus: .authorizedWhenInUse)
        let request = startRequest(using: fixture.service)
        await Task.yield()

        XCTAssertEqual(
            fixture.provider.requestedAccuracyMeters,
            [PeeLocationPolicy.prototype.preferredHorizontalAccuracyMeters]
        )
        fixture.provider.send(.location(measurement(
            at: fixture.clock.now,
            accuracy: PeeLocationPolicy.prototype.maximumHorizontalAccuracyMeters
        )))

        let fix = try await request.value
        XCTAssertEqual(fix.horizontalAccuracyMeters, 25)
    }

    func testRetriesAnUnsuitableFixThenReturnsTheNextSuitableFix() async throws {
        let fixture = makeFixture(authorizationStatus: .authorizedWhenInUse)
        let request = startRequest(using: fixture.service)
        await Task.yield()

        fixture.provider.send(.location(measurement(
            at: fixture.clock.now,
            accuracy: PeeLocationPolicy.prototype.maximumHorizontalAccuracyMeters + 1
        )))
        XCTAssertEqual(fixture.provider.requestedAccuracyMeters.count, 2)

        fixture.provider.send(.location(measurement(
            at: fixture.clock.now,
            accuracy: 5
        )))
        let fix = try await request.value

        XCTAssertEqual(fix.horizontalAccuracyMeters, 5)
        XCTAssertEqual(fixture.provider.stopCount, 1)
    }

    func testExpiredFixIsRejectedAndReportedWhenAcquisitionTimesOut() async {
        let fixture = makeFixture(authorizationStatus: .authorizedWhenInUse)
        let request = startRequest(using: fixture.service)
        await Task.yield()

        fixture.provider.send(.location(measurement(
            at: fixture.clock.now.addingTimeInterval(-PeeLocationPolicy.prototype.maximumFixAge - 1),
            accuracy: 5
        )))
        fixture.scheduler.fire()

        await assertError(request, equals: .staleFix)
        XCTAssertEqual(fixture.scheduler.scheduledDuration, PeeLocationPolicy.prototype.maximumAcquisitionWait)
        XCTAssertEqual(fixture.provider.stopCount, 1)
    }

    func testTimeoutReturnsNoReplacementLocationAndStopsProvider() async {
        let fixture = makeFixture(authorizationStatus: .authorizedWhenInUse)
        let request = startRequest(using: fixture.service)
        await Task.yield()

        fixture.scheduler.fire()

        await assertError(request, equals: .timedOut)
        XCTAssertEqual(fixture.provider.stopCount, 1)
    }

    func testInvalidCoordinatesAreRejectedWithoutReturningAReplacement() async {
        let fixture = makeFixture(authorizationStatus: .authorizedWhenInUse)
        let request = startRequest(using: fixture.service)
        await Task.yield()

        fixture.provider.send(.location(LocationMeasurement(
            latitude: 91,
            longitude: 13.405,
            capturedAt: fixture.clock.now,
            horizontalAccuracyMeters: 5
        )))
        fixture.scheduler.fire()

        await assertError(request, equals: .invalidMeasurement)
        XCTAssertEqual(fixture.provider.stopCount, 1)
    }

    func testCancellingRequestStopsProviderAndReturnsCancellation() async {
        let fixture = makeFixture(authorizationStatus: .authorizedWhenInUse)
        let request = startRequest(using: fixture.service)
        await Task.yield()

        request.cancel()

        await assertError(request, equals: .cancelled)
        XCTAssertEqual(fixture.provider.stopCount, 1)
    }

    func testLateCancellationDoesNotCancelTheNextRequest() async throws {
        let fixture = makeFixture(authorizationStatus: .authorizedWhenInUse)
        let first = startRequest(using: fixture.service)
        await Task.yield()

        first.cancel()
        fixture.provider.send(.location(measurement(at: fixture.clock.now, accuracy: 5)))

        let deliverNextFix = Task { @MainActor in
            await Task.yield()
            fixture.provider.send(.location(measurement(at: fixture.clock.now, accuracy: 10)))
        }
        let next = try await fixture.service.requestFix()
        await deliverNextFix.value
        let firstFix = try await first.value

        XCTAssertEqual(firstFix.horizontalAccuracyMeters, 5)
        XCTAssertEqual(next.horizontalAccuracyMeters, 10)
        XCTAssertEqual(fixture.provider.stopCount, 2)
    }

    func testDeniedRestrictedAndUndeterminedAuthorizationAreDistinct() async {
        let denied = makeFixture(authorizationStatus: .denied)
        let deniedRequest = startRequest(using: denied.service)
        await Task.yield()
        await assertError(deniedRequest, equals: .permissionDenied)

        let restricted = makeFixture(authorizationStatus: .restricted)
        let restrictedRequest = startRequest(using: restricted.service)
        await Task.yield()
        await assertError(restrictedRequest, equals: .permissionRestricted)

        let undetermined = makeFixture()
        let undeterminedRequest = startRequest(using: undetermined.service)
        await Task.yield()
        undetermined.scheduler.fire()
        await assertError(undeterminedRequest, equals: .authorizationNotGranted)
    }

    func testRetryAfterUndeterminedAuthorizationRequestsPermissionAgain() async {
        let fixture = makeFixture()
        let firstRequest = startRequest(using: fixture.service)
        await Task.yield()
        fixture.scheduler.fire()
        await assertError(firstRequest, equals: .authorizationNotGranted)

        let retry = startRequest(using: fixture.service)
        await Task.yield()

        XCTAssertEqual(fixture.provider.authorizationRequestCount, 2)
        retry.cancel()
        await assertError(retry, equals: .cancelled)
    }

    func testReducedAccuracyAndDisabledServicesAreReported() async {
        let reduced = makeFixture(
            authorizationStatus: .authorizedWhenInUse,
            accuracyAuthorization: .reduced
        )
        let reducedRequest = startRequest(using: reduced.service)
        await Task.yield()
        await assertError(reducedRequest, equals: .reducedAccuracy)
        XCTAssertEqual(reduced.provider.requestedAccuracyMeters, [])

        let disabled = makeFixture(
            authorizationStatus: .authorizedWhenInUse,
            locationServicesEnabled: false
        )
        let disabledRequest = startRequest(using: disabled.service)
        await Task.yield()
        await assertError(disabledRequest, equals: .locationServicesDisabled)
    }

    func testAuthorizationChangesDuringAcquisitionStopTheRequest() async {
        let fixture = makeFixture(authorizationStatus: .authorizedWhenInUse)
        let request = startRequest(using: fixture.service)
        await Task.yield()

        fixture.provider.authorizationStatus = .denied
        fixture.provider.send(.authorizationChanged)

        await assertError(request, equals: .permissionDenied)
        XCTAssertEqual(fixture.provider.stopCount, 1)
    }

    func testLocationUnavailableRetriesAndTechnicalFailureIsSurfaced() async {
        let retry = makeFixture(authorizationStatus: .authorizedWhenInUse)
        let retryRequest = startRequest(using: retry.service)
        await Task.yield()
        retry.provider.send(.failure(.locationUnavailable))
        XCTAssertEqual(retry.provider.requestedAccuracyMeters.count, 2)
        retry.provider.send(.location(measurement(at: retry.clock.now, accuracy: 8)))
        do {
            _ = try await retryRequest.value
        } catch {
            XCTFail("Expected a later valid fix, received \(error).")
        }

        let technical = makeFixture(authorizationStatus: .authorizedWhenInUse)
        let technicalRequest = startRequest(using: technical.service)
        await Task.yield()
        technical.provider.send(.failure(.technical))
        await assertError(technicalRequest, equals: .technicalFailure)
    }

    func testOnlyOneLocationRequestCanBeActive() async {
        let fixture = makeFixture(authorizationStatus: .authorizedWhenInUse)
        let firstRequest = startRequest(using: fixture.service)
        await Task.yield()

        do {
            _ = try await fixture.service.requestFix()
            XCTFail("Expected a concurrent location request to be rejected.")
        } catch {
            XCTAssertEqual(error as? LocationFixAcquisitionError, .requestAlreadyInProgress)
        }

        firstRequest.cancel()
        await assertError(firstRequest, equals: .cancelled)
    }

    private func startRequest(
        using service: LocationFixService
    ) -> Task<GeoLocation, Error> {
        Task { @MainActor in
            try await service.requestFix()
        }
    }

    private func assertError(
        _ task: Task<GeoLocation, Error>,
        equals expectedError: LocationFixAcquisitionError,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async {
        do {
            _ = try await task.value
            XCTFail("Expected \(expectedError).", file: file, line: line)
        } catch {
            XCTAssertEqual(error as? LocationFixAcquisitionError, expectedError, file: file, line: line)
        }
    }

    private func measurement(at date: Date, accuracy: Double) -> LocationMeasurement {
        LocationMeasurement(
            latitude: 52.52,
            longitude: 13.405,
            capturedAt: date,
            horizontalAccuracyMeters: accuracy
        )
    }

    private func makeFixture(
        authorizationStatus: LocationAuthorizationStatus = .notDetermined,
        accuracyAuthorization: LocationAccuracyAuthorization = .full,
        locationServicesEnabled: Bool = true
    ) -> (
        service: LocationFixService,
        provider: FakeLocationFixProvider,
        scheduler: ManualLocationTimeoutScheduler,
        clock: FixedLocationClock
    ) {
        let provider = FakeLocationFixProvider(
            authorizationStatus: authorizationStatus,
            accuracyAuthorization: accuracyAuthorization,
            locationServicesEnabled: locationServicesEnabled
        )
        let scheduler = ManualLocationTimeoutScheduler()
        let clock = FixedLocationClock()
        let service = LocationFixService(
            provider: provider,
            timeoutScheduler: scheduler,
            now: { clock.now }
        )
        return (service, provider, scheduler, clock)
    }
}

@MainActor
private final class FakeLocationFixProvider: LocationFixProviding {
    var locationServicesEnabled: Bool
    var authorizationStatus: LocationAuthorizationStatus
    var accuracyAuthorization: LocationAccuracyAuthorization
    var eventHandler: (@MainActor (LocationProviderEvent) -> Void)?

    private(set) var authorizationRequestCount = 0
    private(set) var requestedAccuracyMeters: [Double] = []
    private(set) var stopCount = 0

    init(
        authorizationStatus: LocationAuthorizationStatus,
        accuracyAuthorization: LocationAccuracyAuthorization,
        locationServicesEnabled: Bool
    ) {
        self.authorizationStatus = authorizationStatus
        self.accuracyAuthorization = accuracyAuthorization
        self.locationServicesEnabled = locationServicesEnabled
    }

    func requestWhenInUseAuthorization() {
        authorizationRequestCount += 1
    }

    func requestLocation(desiredAccuracyMeters: Double) {
        requestedAccuracyMeters.append(desiredAccuracyMeters)
    }

    func stop() {
        stopCount += 1
    }

    func send(_ event: LocationProviderEvent) {
        eventHandler?(event)
    }
}

@MainActor
private final class ManualLocationTimeoutScheduler: LocationTimeoutScheduling {
    private(set) var scheduledDuration: TimeInterval?
    private var scheduledTask: ManualLocationScheduledTask?

    func schedule(
        after duration: TimeInterval,
        action: @escaping @MainActor () -> Void
    ) -> any LocationScheduledTask {
        scheduledDuration = duration
        let task = ManualLocationScheduledTask(action: action)
        scheduledTask = task
        return task
    }

    func fire() {
        scheduledTask?.fire()
    }
}

@MainActor
private final class ManualLocationScheduledTask: LocationScheduledTask {
    private let action: @MainActor () -> Void
    private var isCancelled = false

    init(action: @escaping @MainActor () -> Void) {
        self.action = action
    }

    func cancel() {
        isCancelled = true
    }

    func fire() {
        guard !isCancelled else { return }
        action()
    }
}

@MainActor
private final class FixedLocationClock {
    let now = Date(timeIntervalSince1970: 1_000)
}
