import Foundation
import Observation

/// Lokaler, sitzungsbasierter Mockdatenbestand. Keine Persistenz, keine Netzwerkkommunikation.
@Observable
final class PeeStore {
    private(set) var pees: [PeePreview]

    init(pees: [PeePreview] = MockData.seedPees()) {
        self.pees = pees
    }

    var ownPees: [PeePreview] {
        pees.filter(\.isOwn).sorted { $0.createdAt > $1.createdAt }
    }

    func pee(withID id: PeeID) -> PeePreview? {
        pees.first { $0.id == id }
    }

    @discardableResult
    func addSimulatedOwnPee(
        title: String,
        message: String,
        validity: ValidityOption,
        hasImagePlaceholder: Bool,
        now: Date = .now
    ) throws -> PeePreview {
        let origin = try GeoLocation(
            latitude: MockData.demoLatitude,
            longitude: MockData.demoLongitude,
            capturedAt: now,
            horizontalAccuracyMeters: 8
        )
        let metadata = PeeMetadata(
            authorID: MockData.localAuthorID,
            origin: origin,
            publishedAt: now,
            title: title
        )
        let content = try PeeContent(text: message)
        let pee = try Pee.publish(metadata: metadata, content: content)
        let preview = PeePreview(
            pee: pee,
            authorName: "Du",
            isOwn: true,
            demoValidUntil: now.addingTimeInterval(validity.duration),
            locationName: MockData.demoLocationName,
            hasImagePlaceholder: hasImagePlaceholder,
            authorKeepAlive: .aktiv,
            isSimulated: true
        )

        pees.insert(preview, at: 0)
        return preview
    }

    func revokePee(withID id: PeeID, now: Date = .now) throws {
        guard let index = pees.firstIndex(where: { $0.id == id }) else {
            throw PeeStoreError.notFound
        }

        let revokedPee = try pees[index].pee.revoked(by: MockData.localAuthorID, at: now)
        pees[index] = pees[index].replacingPee(revokedPee)
    }
}

enum PeeStoreError: Error {
    case notFound
}
