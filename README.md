# Placessenger

Placessenger ist eine ortsgebundene Social-Messaging-App: Menschen hinterlassen Pees an realen Orten und andere entdecken und rufen sie bewusst ab. Die Produktphilosophie lautet: **„Geh raus. Entdecke das Leben.“ – „Die Welt ist kein Feed.“ – „Nicht das Telefon ist das Erlebnis, das Erlebnis ist das Erlebnis.“**

## Entwicklungsstand

Früher interaktiver iOS-UI-Prototyp mit Swift und SwiftUI. Er enthält lokale Mockdaten, eine MapKit-Demo-Karte und navigierbare Ansichten. Noch nicht implementiert sind produktive Persistenz, echte Standortbestimmung, Backend, Netzwerk-/Peer-to-Peer-Kommunikation, Kryptografie und Authentifizierung. Der Projektinhaber berichtet von einer erfolgreichen Installation über TestFlight; dies ist aus dem Repository nicht unabhängig verifiziert. Details und Einschränkungen: [`docs/PROJECT_STATUS.md`](docs/PROJECT_STATUS.md).

Placessenger ist ein Monorepo: `ios/` enthält den bestehenden Prototyp; `android/`, `backend/` und `infra/` sind Platzhalter. Visual Studio Code mit GitHub Copilot ist die zentrale Agentenumgebung, Xcode und Android Studio bleiben die nativen Entwicklungsumgebungen.

## Lokal starten

Voraussetzungen und reproduzierbare Befehle hängen von der installierten Xcode-Version ab. Projekt und Scheme heißen `Placessenger`; die Projektdatei hat das Format `ios/Placessenger.xcodeproj/project.xcproj` (nicht das klassische `project.pbxproj`). In Xcode das Projekt öffnen, Scheme `Placessenger` und einen verfügbaren iOS-Simulator wählen, dann Build/Run ausführen. CLI-Übersicht:

```sh
xcodebuild -list -project ios/Placessenger.xcodeproj
xcodebuild -project ios/Placessenger.xcodeproj -scheme Placessenger -configuration Debug -destination 'generic/platform=iOS Simulator' build
```

Das aktuell konfigurierte iOS Deployment Target ist 27.2; siehe [Projektstatus](docs/PROJECT_STATUS.md). Es ist deshalb nicht als iOS-17-kompatibel dokumentiert.

## Dokumentation

- [Produktvision](docs/PRODUCT_VISION.md)
- [Architektur-Zielbild](docs/ARCHITECTURE.md) und [akzeptierte Architekturgrundlagen](docs/ARCHITECTURE_BASELINE.md)
- [Roadmap](docs/ROADMAP.md), [offene Entscheidungen](docs/OPEN_DECISIONS.md), [ADRs](docs/adr/README.md)
- [Sicherheit](docs/SECURITY.md), [Entwicklung](docs/DEVELOPMENT.md), [Projektstatus](docs/PROJECT_STATUS.md)
- [Repository-Struktur](docs/REPOSITORY_STRUCTURE.md) und [Monorepo-Entscheidung](docs/adr/ADR-031-monorepo-development-environment.md)
- Verbindliche Agentenregeln: [`AGENTS.md`](AGENTS.md); Copilot-Einstieg: [`.github/copilot-instructions.md`](.github/copilot-instructions.md)

Das Repository befindet sich in einer frühen Implementierungsphase. Architekturdetails für die zukünftige Infrastruktur sind teilweise akzeptiert, vorgeschlagen oder offen; sie sind nicht mit implementierten Funktionen gleichzusetzen.
