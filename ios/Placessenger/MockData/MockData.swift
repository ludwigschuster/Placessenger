import Foundation
import MapKit

/// Local sample data for the UI prototype. These records are simulated, not user publications.
enum MockData {
    static let demoLatitude = 52.5200
    static let demoLongitude = 13.4050
    static let demoLocationName = "Berlin-Mitte"
    static let localAuthorID = AuthorID()

    static let demoRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: demoLatitude, longitude: demoLongitude),
        span: MKCoordinateSpan(latitudeDelta: 0.035, longitudeDelta: 0.035)
    )

    static func seedPees(now: Date = .now) -> [PeePreview] {
        [
            makePreview(
                title: "Ein kleiner Geheimtipp",
                message: "Im Hinterhof am Hackeschen Markt gibt es einen Kaffee, der nach dem Trubel am besten schmeckt. Frag nach dem Platz mit den grünen Stühlen.",
                authorName: "Mara W.",
                isOwn: false,
                createdAt: now.addingTimeInterval(-3 * 3_600),
                validUntil: now.addingTimeInterval(20 * 3_600),
                locationName: "Hackescher Hof",
                latitude: 52.5252,
                longitude: 13.4019,
                hasImagePlaceholder: true,
                authorKeepAlive: .aktiv
            ),
            makePreview(
                title: "Hier ist etwas Besonderes passiert",
                message: "Genau auf dieser Bank habe ich im Winter die erste Schneeflocke des Jahres gesehen. Setz dich kurz hin und schau.",
                authorName: "Ben L.",
                isOwn: false,
                createdAt: now.addingTimeInterval(-86_400),
                validUntil: now.addingTimeInterval(2 * 86_400),
                locationName: "Tiergarten am Spreeufer",
                latitude: 52.5163,
                longitude: 13.3777,
                hasImagePlaceholder: false,
                authorKeepAlive: .aktiv
            ),
            makePreview(
                title: "Mein Lieblingsplatz",
                message: "Die Bank mit Blick aufs Wasser. Am schönsten zwischen 18 und 19 Uhr, wenn die Sonne flach über den Kanal fällt.",
                authorName: "Lea S.",
                isOwn: false,
                createdAt: now.addingTimeInterval(-5 * 86_400),
                validUntil: now.addingTimeInterval(3 * 86_400),
                locationName: "Märkisches Ufer",
                latitude: 52.5108,
                longitude: 13.4205,
                hasImagePlaceholder: true,
                authorKeepAlive: .pausiert
            ),
            makePreview(
                title: "Eine Nachricht für Entdecker",
                message: "Wer bis hierher gelaufen ist, hat schon mehr gesehen als die meisten. Geh weiter, es lohnt sich.",
                authorName: "Nora F.",
                isOwn: false,
                createdAt: now.addingTimeInterval(-40 * 60),
                validUntil: now.addingTimeInterval(5 * 3_600),
                locationName: "Invalidenpark",
                latitude: 52.5285,
                longitude: 13.3795,
                hasImagePlaceholder: false,
                authorKeepAlive: .aktiv
            ),
            makePreview(
                title: "Morgenlicht am Kanal",
                message: "Der Kanal ist um sieben Uhr still. Nur Enten, ein Fahrrad und ich.",
                authorName: "Du",
                isOwn: true,
                createdAt: now.addingTimeInterval(-2 * 86_400),
                validUntil: now.addingTimeInterval(86_400),
                locationName: "Landwehrkanal",
                latitude: 52.5012,
                longitude: 13.4128,
                hasImagePlaceholder: false,
                authorKeepAlive: .aktiv
            ),
            makePreview(
                title: "Probelauf",
                message: "Testnachricht, bitte ignorieren.",
                authorName: "Du",
                isOwn: true,
                createdAt: now.addingTimeInterval(-5 * 3_600),
                validUntil: now.addingTimeInterval(19 * 3_600),
                locationName: "Alexanderplatz",
                latitude: 52.5219,
                longitude: 13.4132,
                hasImagePlaceholder: false,
                authorKeepAlive: .aktiv,
                revokedAt: now.addingTimeInterval(-3_600)
            ),
        ]
    }

    private static func makePreview(
        title: String?,
        message: String,
        authorName: String,
        isOwn: Bool,
        createdAt: Date,
        validUntil: Date,
        locationName: String,
        latitude: Double,
        longitude: Double,
        hasImagePlaceholder: Bool,
        authorKeepAlive: KeepAliveStatus,
        revokedAt: Date? = nil
    ) -> PeePreview {
        let authorID = isOwn ? localAuthorID : AuthorID()
        let peeID = PeeID()

        do {
            let origin = try GeoLocation(
                latitude: latitude,
                longitude: longitude,
                capturedAt: createdAt,
                horizontalAccuracyMeters: 8
            )
            let metadata = PeeMetadata(
                id: peeID,
                authorID: authorID,
                origin: origin,
                publishedAt: createdAt,
                title: title
            )
            let content = try PeeContent(text: message)
            var pee = try Pee.publish(metadata: metadata, content: content)
            if let revokedAt {
                pee = try pee.revoked(by: authorID, at: revokedAt)
            }

            return PeePreview(
                pee: pee,
                authorName: authorName,
                isOwn: isOwn,
                demoValidUntil: validUntil,
                locationName: locationName,
                hasImagePlaceholder: hasImagePlaceholder,
                authorKeepAlive: authorKeepAlive,
                isSimulated: true
            )
        } catch {
            preconditionFailure("Invalid mock Pee fixture: \(error)")
        }
    }
}
