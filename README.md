# Placessenger

**Die Welt ist kein Feed.** Geh raus. Entdecke das Leben.

Placessenger verbindet Menschen mit realen Orten und miteinander. Nutzer hinterlassen ortsgebundene Nachrichten – **Pees** –, die andere bewusst entdecken und abrufen können. Das Smartphone ist Werkzeug für das Erlebnis; das reale Leben steht im Mittelpunkt.

## Architektur in Kürze

Pee-Inhalte sollen ausschließlich dezentral auf Teilnehmergeräten liegen. Ein zentrales Backend ist für notwendige Metadaten, ein Peer-Verzeichnis und Gültigkeitsverwaltung vorgesehen, nicht für die Speicherung von Inhalten. Fremde Pees werden erst nach bewusster Interaktion abgerufen. Details und Grenzen stehen in den [Architekturgrundlagen](docs/ARCHITECTURE_BASELINE.md).

Die Apps entstehen nativ: Swift/SwiftUI für iOS, Kotlin für Android. Gemäß [ADR-035](docs/adr/ADR-035-backend-technology-and-infrastructure.md) verwendet das Backend Go, PostgreSQL/PostGIS, REST/JSON und OpenAPI als modularer Monolith; getrennte Container werden über Docker Compose orchestriert.

## Aktueller Stand

- **Implementiert:** Ein lokaler iOS-Testprototyp erstellt Text-Pees mit Standortfix, speichert sie mit SwiftData, zeigt sie auf einer MapKit-Karte und in einer Liste an und erlaubt lokalen Widerruf. Globale Veröffentlichung und Gültigkeit werden nicht behauptet.
- **Auf einem iPhone bestätigt:** Der Projektinhaber prüfte am 22. Dezember 2026 die Live-Karte sowie Erstellung und Anzeige eines lokalen Pee und dessen Erhalt nach vollständigem Beenden und Neustart der App.
- **Automatisiert geprüft:** Domain, Anwendung, Persistenz, Standortdienst und Kartenlogik werden durch SwiftPM-Tests abgedeckt. Die Backend-Foundation wurde mit Go-Tests und Builds geprüft; der PostGIS-Integrationstest wurde mangels Datenbankzugang übersprungen.
- **Backend-Foundation:** Technische Health-/Readiness-Endpunkte, PostgreSQL-Anbindung, PostGIS-Initialisierung und Compose-Konfiguration sind implementiert. Container-, Datenbank- und Synology-Betrieb sind **noch nicht validiert**; kein Deployment oder produktiver Backenddienst ist nachgewiesen.
- **Geplant:** Android ist ein Platzhalter. Discovery, zentrale Gültigkeitsverwaltung, Peer-Verzeichnis, Authentifizierung und P2P-Inhaltsabruf sind noch nicht implementiert.

Der [Projektstatus](docs/PROJECT_STATUS.md) unterscheidet Ergebnisse, frühere Berichte und ausstehende Geräte-, Backup- und TestFlight-Prüfungen im Detail.

## Repository

| Bereich | Inhalt |
|---|---|
| [ios/](ios/) | Native iOS-App und SwiftPM-Tests |
| [android/](android/) | Platzhalter für die native Android-App |
| [backend/](backend/) | Technische Go-Foundation und OpenAPI |
| [infra/](infra/) | Compose-Konfiguration und private Deployment-Vorbereitung |
| [docs/](docs/) | Produkt, Architektur, Sicherheit, Roadmap und ADRs |
| [scripts/](scripts/) | Platzhalter für gemeinsame Automatisierung |

## Entwicklung und Tests

VS Code mit GitHub Copilot ist die zentrale Agentenumgebung; Xcode und Android Studio bleiben die nativen Entwicklungsumgebungen. Für iOS ist eine zum Projektformat kompatible Xcode-Version nötig; die dokumentierte Toolchain ist Xcode 27.3. Das Projekt verwendet `project.xcproj`, nicht `project.pbxproj`.

```sh
xcodebuild -list -project ios/Placessenger.xcodeproj
xcodebuild -project ios/Placessenger.xcodeproj -scheme Placessenger -configuration Debug -destination 'generic/platform=iOS Simulator' build
swift test --package-path ios --scratch-path "$HOME/Library/Developer/Xcode/DerivedData/Placessenger-SwiftPM"
```

Für die Backend-Foundation wird Go 1.27.5 benötigt:

```sh
cd backend
go vet ./...
go test -race -v ./...
go build ./...
```

Ohne gesondert eingerichtete Testdatenbank wird der PostGIS-Integrationstest übersprungen. Ein Build oder Test ersetzt keine reale Geräte-, Datenbank- oder Containerprüfung. Voraussetzungen und spätere private Compose-Schritte stehen in [backend/README.md](backend/README.md) und [infra/README.md](infra/README.md). Kein Deployment ohne ausdrückliche Freigabe.

## Sicherheitsgrenzen

Der lokale Store hat noch keine implementierte gerätegebundene Verschlüsselung; der Backup-Ausschluss ist keine Verschlüsselung. Bis zur gesondert zu beschließenden sicheren Speicherung nur **nicht vertrauliche Testinhalte** verwenden. Bei Geräteverlust oder Deinstallation können lokale Pees verloren gehen. MapKit ist ein externer Apple-Kartendienst; eine Übertragung von Pee-Inhalten an Apple ist nicht implementiert. Die [Sicherheitsdokumentation](docs/SECURITY.md) beschreibt Risiken und Export Compliance.

## Nächste Schritte und Dokumentation

Zunächst stehen Container-/PostGIS- und private Synology-Validierung sowie weitere iPhone-, Berechtigungs- und Backup-Prüfungen aus. Weitere mögliche Meilensteine – Identität und Sicherheit, Backend-Discovery, P2P und Android – sind in der [Roadmap](docs/ROADMAP.md) als Planungsvorschlag eingeordnet, nicht als bereits beschlossene Reihenfolge.

- [Produktvision](docs/PRODUCT_VISION.md), [Architektur](docs/ARCHITECTURE.md) und [offene Entscheidungen](docs/OPEN_DECISIONS.md)
- [ADR-Register](docs/adr/README.md), [Entwicklung und Versionsstrategie](docs/DEVELOPMENT.md) und [Changelog](CHANGELOG.md)
- [Agentenregeln](AGENTS.md), [Copilot-Anweisungen](.github/copilot-instructions.md) und [Repository-Struktur](docs/REPOSITORY_STRUCTURE.md)

Fachliche Versionen folgen plattformübergreifend der dokumentierten Strategie; Versionserhöhungen benötigen die Freigabe des Projektinhabers. Frühere Builds sind keine nachträglich erfundenen Produktversionen.
