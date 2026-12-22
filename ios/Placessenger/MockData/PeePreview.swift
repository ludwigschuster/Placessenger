import CoreLocation
import Foundation

enum KeepAliveStatus: String, Hashable {
    case aktiv
    case pausiert

    var label: String {
        switch self {
        case .aktiv: return "aktiv"
        case .pausiert: return "pausiert"
        }
    }
}

enum PeeStatus: Hashable {
    case gueltig
    case abgelaufen
    case widerrufen

    var label: String {
        switch self {
        case .gueltig: return "Gültig (Demo)"
        case .abgelaufen: return "Abgelaufen (Demo)"
        case .widerrufen: return "Widerrufen (Demo)"
        }
    }
}

enum ValidityOption: String, CaseIterable, Identifiable {
    case eineStunde
    case einTag
    case eineWoche

    var id: String { rawValue }

    var label: String {
        switch self {
        case .eineStunde: return "1 Stunde"
        case .einTag: return "1 Tag"
        case .eineWoche: return "1 Woche"
        }
    }

    var duration: TimeInterval {
        switch self {
        case .eineStunde: return 3_600
        case .einTag: return 86_400
        case .eineWoche: return 604_800
        }
    }
}

struct PeePreview: Identifiable, Hashable {
    let pee: Pee
    let authorName: String
    let isOwn: Bool
    let demoValidUntil: Date
    let locationName: String
    let hasImagePlaceholder: Bool
    let authorKeepAlive: KeepAliveStatus
    let isSimulated: Bool

    var id: PeeID { pee.id }
    var title: String? { pee.metadata.title }
    var message: String { pee.content.text }
    var createdAt: Date { pee.metadata.publishedAt }
    var latitude: Double { pee.metadata.origin.latitude }
    var longitude: Double { pee.metadata.origin.longitude }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    func status(at date: Date = .now) -> PeeStatus {
        if case .revoked = pee.authorControlState {
            return .widerrufen
        }
        if date > demoValidUntil {
            return .abgelaufen
        }
        return .gueltig
    }

    func replacingPee(_ updatedPee: Pee) -> PeePreview {
        PeePreview(
            pee: updatedPee,
            authorName: authorName,
            isOwn: isOwn,
            demoValidUntil: demoValidUntil,
            locationName: locationName,
            hasImagePlaceholder: hasImagePlaceholder,
            authorKeepAlive: authorKeepAlive,
            isSimulated: isSimulated
        )
    }
}

extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
