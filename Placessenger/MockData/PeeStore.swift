import Foundation
import Observation

/// Lokaler, sitzungsbasierter Mockdatenbestand. Keine Persistenz, keine Netzwerkkommunikation.
@Observable
final class PeeStore {
    private(set) var pees: [Pee]

    init(pees: [Pee] = MockData.seedPees()) {
        self.pees = pees
    }

    var ownPees: [Pee] {
        pees.filter(\.isOwn).sorted { $0.createdAt > $1.createdAt }
    }

    func pee(withID id: UUID) -> Pee? {
        pees.first { $0.id == id }
    }

    @discardableResult
    func addOwnPee(
        title: String,
        message: String,
        validity: ValidityOption,
        hasImagePlaceholder: Bool,
        now: Date = .now
    ) -> Pee {
        // Leichter Versatz, damit mehrere eigene Pees nicht exakt übereinanderliegen.
        let offset = Double(pees.filter(\.isOwn).count) * 0.0003
        let pee = Pee(
            id: UUID(),
            title: title,
            message: message,
            authorName: "Du",
            isOwn: true,
            createdAt: now,
            validUntil: now.addingTimeInterval(validity.duration),
            revokedAt: nil,
            locationName: MockData.demoLocationName,
            latitude: MockData.demoLatitude + offset,
            longitude: MockData.demoLongitude,
            hasImagePlaceholder: hasImagePlaceholder,
            authorKeepAlive: .aktiv
        )
        pees.insert(pee, at: 0)
        return pee
    }

    func revokePee(withID id: UUID, now: Date = .now) {
        guard let index = pees.firstIndex(where: { $0.id == id }),
              pees[index].isOwn,
              pees[index].revokedAt == nil else { return }
        pees[index].revokedAt = now
    }
}
