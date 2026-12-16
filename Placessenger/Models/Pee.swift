import Foundation
import CoreLocation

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
        case .gueltig: return "Gültig"
        case .abgelaufen: return "Abgelaufen"
        case .widerrufen: return "Widerrufen"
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

/// Ein Pee: eine ortsgebundene Nachricht (Demo-Modell, rein lokal).
struct Pee: Identifiable, Hashable {
    let id: UUID
    var title: String
    var message: String
    var authorName: String
    var isOwn: Bool
    let createdAt: Date
    let validUntil: Date
    var revokedAt: Date?
    var locationName: String
    var latitude: Double
    var longitude: Double
    var hasImagePlaceholder: Bool
    var authorKeepAlive: KeepAliveStatus

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    func status(at date: Date = .now) -> PeeStatus {
        if revokedAt != nil { return .widerrufen }
        if date > validUntil { return .abgelaufen }
        return .gueltig
    }
}

extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
