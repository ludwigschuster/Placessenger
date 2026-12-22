# Architektur – vorgeschlagenes Zielbild

Dieses Dokument beschreibt eine **vorgeschlagene, noch nicht implementierte** modulare Zielstruktur. Verbindliche fachliche Grenzen sind in [`ARCHITECTURE_BASELINE.md`](ARCHITECTURE_BASELINE.md); konkrete offene Technologien in [`OPEN_DECISIONS.md`](OPEN_DECISIONS.md). Keine Schichtbeschreibung ist als heutiger Produktivzustand zu verstehen.

## Zielschichten

1. **Presentation:** native SwiftUI-Oberfläche, Navigation, Benutzerinteraktionen, Karte sowie Darstellung von Pees und Metadaten.
2. **Application:** Anwendungsfälle und Koordination, etwa Pee erstellen/abrufen/widerrufen und spätere Synchronisierung.
3. **Domain:** plattformübergreifend verständliche Fachmodelle, Identitäten, Gültigkeit, Autorisierung und Pee-Regeln; Protokoll- und Datenformate sollen keine unnötigen iOS-Annahmen enthalten.
4. **Local Persistence:** eigene Pees und bewusst abgerufene fremde Inhalte, lokale Metadaten, Gültigkeit und Entfernung ungültiger Kopien. Technologie und Backup-Verhalten offen.
5. **Location Services:** Berechtigungen, Standortbestimmung, geografische Entdeckung und Distanzberechnung.
6. **Identity & Security:** Identitäten, Schlüssel, Signaturen, Berechtigungsprüfung und Verschlüsselung. Noch nicht produktiv implementiert; keine eigenen Kryptografiealgorithmen.
7. **Peer-to-Peer Communication:** Discovery, Verbindungsaufbau, bewusster Inhaltsabruf, passive Replikation, Integritätsprüfung und Verfügbarkeit. Plattform-Hintergrundgrenzen früh prüfen.
8. **Backend Metadata Services:** minimale Metadaten-/Peer-Verzeichnisse, Verwaltungsinformationen, KeepAlive, Gültigkeits- und Widerrufsinformationen. Keine Nachrichteninhalte.

## Heutiger Stand und Abweichungen

Der aktuelle iOS-Target ist ein einzelnes SwiftUI-App-Target. `Views/`, `Components/`, `Models/`, `MockData/` und `Theme/` bilden eine erste Dateiorganisation, aber noch keine formalen Module oder Ports/Adapter. `PeeStore` ist ein `@Observable` sitzungsbasierter In-Memory-Store mit Beispieldaten. `Pee` ist ein vom UI getrenntes Swift-Domain-Model; `Pee.publish` prüft die in ADR-033 festgelegte Standortgenauigkeit und Fix-Altersgrenze. `DiscoverView` nutzt MapKit mit fester Demo-Region; es wird keine echte Standortberechtigung angefordert. Das Erstellungsformular und die Standortmessung bleiben simuliert. Die 20-Sekunden-Warte-/Wiederholungslogik, UI-Fehlerbehandlung, Bilder, KeepAlive und Profilinformationen sind nicht produktiv implementiert.

Nicht vorhanden: persistente Speicherung, produktive Core-Location-Integration, Backend, Netzwerk, Peer-Verzeichnis, P2P, produktive Authentifizierung, Kryptografie, sichere Schlüsselverwaltung, produktive Gültigkeitszertifikate oder Synchronisierung. Android und gemeinsame Fach-/Protokollschicht existieren nicht. Pee-Domain-Unit-Tests laufen separat über SwiftPM; es gibt kein Xcode-Testtarget. Siehe [`PROJECT_STATUS.md`](PROJECT_STATUS.md).

## Architekturübergreifende Anforderungen

Bei künftiger Arbeit sind Interoperabilität iOS/Android, Testbarkeit, Datenschutz und Metadatenminimierung, sichere lokale Speicherung, kontrollierte Kommunikation, Offline-Fähigkeit, Energieverbrauch, begrenzte mobile Hintergrundausführung, Wartbarkeit, sichere Fehlerbehandlung und Barrierefreiheit zu berücksichtigen. Keine dauerhaften Hintergrundverbindungen oder Serverdienste auf mobilen Plattformen voraussetzen. Die Auswirkungen auf Peer-Erreichbarkeit, Replikation und Author KeepAlive frühzeitig prototypisch untersuchen.

Die Produktphilosophie und passive Replikation (ADR-029) begrenzen technische Entwürfe. Bewusster Inhaltsabruf, Widerruf und keine zentrale Inhaltsdatenbank sind Architekturgrenzen, nicht allein UI-Eigenschaften.
