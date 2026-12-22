import Foundation
import Observation
#if SWIFT_PACKAGE
import PeeDomain
import PeeLocation
#endif

enum PeeEditorPhase: Equatable {
    case editing
    case locating
    case saving
    case saved
}

enum PeeEditorFailure: Equatable {
    case emptyText
    case location(LocationFixAcquisitionError)
    case identityOrStorage
    case unconfirmedSave
}

@MainActor
@Observable
final class PeeEditorModel {
    var title = ""
    var message = ""
    private(set) var phase: PeeEditorPhase = .editing
    private(set) var failure: PeeEditorFailure?
    private(set) var pendingReplica: LocalPeeReplica?

    private let application: LocalPeeApplication
    private let location: any PeeLocationAcquiring
    private let now: @MainActor () -> Date

    init(
        application: LocalPeeApplication,
        location: any PeeLocationAcquiring,
        now: @escaping @MainActor () -> Date = { .now }
    ) {
        self.application = application
        self.location = location
        self.now = now
    }

    var isBusy: Bool { phase == .locating || phase == .saving }

    func submit() async {
        guard !isBusy, phase != .saved else { return }
        failure = nil
        phase = .saving

        do {
            _ = try application.repository()
        } catch {
            failure = .identityOrStorage
            phase = .editing
            return
        }

        do {
            if application.pendingPeeID != nil {
                if try application.resolvePendingCreation() {
                    pendingReplica = nil
                    phase = .saved
                    return
                }
                pendingReplica = nil
            }
        } catch {
            failure = .unconfirmedSave
            phase = .editing
            return
        }

        let content: PeeContent
        do {
            content = try PeeContent(text: message)
        } catch {
            failure = .emptyText
            phase = .editing
            return
        }

        let author: AuthorID
        do {
            author = try application.authorID()
        } catch {
            failure = .identityOrStorage
            phase = .editing
            return
        }

        phase = .locating
        let fix: GeoLocation
        do {
            fix = try await location.requestFix()
            try Task.checkCancellation()
        } catch let error as LocationFixAcquisitionError {
            failure = .location(error)
            phase = .editing
            return
        } catch is CancellationError {
            failure = .location(.cancelled)
            phase = .editing
            return
        } catch {
            failure = .location(.technicalFailure)
            phase = .editing
            return
        }

        phase = .saving
        await Task.yield()
        guard !Task.isCancelled else {
            failure = .location(.cancelled)
            phase = .editing
            return
        }
        do {
            let date = now()
            let pee = try Pee.publish(
                metadata: PeeMetadata(
                    authorID: author,
                    origin: fix,
                    publishedAt: date,
                    title: title
                ),
                content: content
            )
            let replica = try LocalPeeReplica(pee: pee, source: .authorOriginal, storedAt: date)
            pendingReplica = replica
            try application.saveCreation(replica)
            pendingReplica = nil
            phase = .saved
        } catch PeeDomainError.locationFixTooOld {
            failure = .location(.staleFix)
            phase = .editing
        } catch PeeDomainError.locationAccuracyExceedsLimit {
            failure = .location(.insufficientAccuracy)
            phase = .editing
        } catch PeeDomainError.locationCapturedAfterPublication {
            failure = .location(.invalidMeasurement)
            phase = .editing
        } catch {
            failure = pendingReplica == nil ? .identityOrStorage : .unconfirmedSave
            phase = .editing
        }
    }
}
