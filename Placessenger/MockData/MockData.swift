import Foundation
import MapKit

/// Lokale Beispieldaten für den Prototyp.
enum MockData {
    static let demoLatitude = 52.5200
    static let demoLongitude = 13.4050
    static let demoLocationName = "Berlin-Mitte"

    static let demoRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: demoLatitude, longitude: demoLongitude),
        span: MKCoordinateSpan(latitudeDelta: 0.035, longitudeDelta: 0.035)
    )

    static func seedPees(now: Date = .now) -> [Pee] {
        [
            Pee(
                id: UUID(),
                title: "Ein kleiner Geheimtipp",
                message: "Im Hinterhof am Hackeschen Markt gibt es einen Kaffee, der nach dem Trubel am besten schmeckt. Frag nach dem Platz mit den grünen Stühlen.",
                authorName: "Mara W.",
                isOwn: false,
                createdAt: now.addingTimeInterval(-3 * 3_600),
                validUntil: now.addingTimeInterval(20 * 3_600),
                revokedAt: nil,
                locationName: "Hackescher Hof",
                latitude: 52.5252,
                longitude: 13.4019,
                hasImagePlaceholder: true,
                authorKeepAlive: .aktiv
            ),
            Pee(
                id: UUID(),
                title: "Hier ist etwas Besonderes passiert",
                message: "Genau auf dieser Bank habe ich im Winter die erste Schneeflocke des Jahres gesehen. Setz dich kurz hin und schau.",
                authorName: "Ben L.",
                isOwn: false,
                createdAt: now.addingTimeInterval(-86_400),
                validUntil: now.addingTimeInterval(2 * 86_400),
                revokedAt: nil,
                locationName: "Tiergarten am Spreeufer",
                latitude: 52.5163,
                longitude: 13.3777,
                hasImagePlaceholder: false,
                authorKeepAlive: .aktiv
            ),
            Pee(
                id: UUID(),
                title: "Mein Lieblingsplatz",
                message: "Die Bank mit Blick aufs Wasser. Am schönsten zwischen 18 und 19 Uhr, wenn die Sonne flach über den Kanal fällt.",
                authorName: "Lea S.",
                isOwn: false,
                createdAt: now.addingTimeInterval(-5 * 86_400),
                validUntil: now.addingTimeInterval(3 * 86_400),
                revokedAt: nil,
                locationName: "Märkisches Ufer",
                latitude: 52.5108,
                longitude: 13.4205,
                hasImagePlaceholder: true,
                authorKeepAlive: .pausiert
            ),
            Pee(
                id: UUID(),
                title: "Eine Nachricht für Entdecker",
                message: "Wer bis hierher gelaufen ist, hat schon mehr gesehen als die meisten. Geh weiter, es lohnt sich.",
                authorName: "Nora F.",
                isOwn: false,
                createdAt: now.addingTimeInterval(-40 * 60),
                validUntil: now.addingTimeInterval(5 * 3_600),
                revokedAt: nil,
                locationName: "Invalidenpark",
                latitude: 52.5285,
                longitude: 13.3795,
                hasImagePlaceholder: false,
                authorKeepAlive: .aktiv
            ),
            Pee(
                id: UUID(),
                title: "Morgenlicht am Kanal",
                message: "Der Kanal ist um sieben Uhr still. Nur Enten, ein Fahrrad und ich.",
                authorName: "Du",
                isOwn: true,
                createdAt: now.addingTimeInterval(-2 * 86_400),
                validUntil: now.addingTimeInterval(86_400),
                revokedAt: nil,
                locationName: "Landwehrkanal",
                latitude: 52.5012,
                longitude: 13.4128,
                hasImagePlaceholder: false,
                authorKeepAlive: .aktiv
            ),
            Pee(
                id: UUID(),
                title: "Probelauf",
                message: "Testnachricht, bitte ignorieren.",
                authorName: "Du",
                isOwn: true,
                createdAt: now.addingTimeInterval(-5 * 3_600),
                validUntil: now.addingTimeInterval(19 * 3_600),
                revokedAt: now.addingTimeInterval(-3_600),
                locationName: "Alexanderplatz",
                latitude: 52.5219,
                longitude: 13.4132,
                hasImagePlaceholder: false,
                authorKeepAlive: .aktiv
            ),
        ]
    }
}
