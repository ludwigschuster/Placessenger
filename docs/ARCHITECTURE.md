# Architektur – geplanter Aufbau

Dieses Dokument beschreibt eine **vorgeschlagene, noch nicht implementierte** modulare Zielstruktur. Verbindliche fachliche Grenzen sind in [`ARCHITECTURE_BASELINE.md`](ARCHITECTURE_BASELINE.md); konkrete offene Technologien in [`OPEN_DECISIONS.md`](OPEN_DECISIONS.md). Keine Schichtbeschreibung ist als heutiger Produktivzustand zu verstehen.

## Zielschichten

1. **Presentation:** native SwiftUI-Oberfläche, Navigation, Benutzerinteraktionen, Karte sowie Darstellung von Pees und Metadaten.
2. **Application:** Anwendungsfälle und Koordination, etwa Pee erstellen/abrufen/widerrufen und spätere Synchronisierung.
3. **Domain:** plattformübergreifend verständliche Fachmodelle, Identitäten, Gültigkeit, Autorisierung und Pee-Regeln; Protokoll- und Datenformate sollen keine unnötigen iOS-Annahmen enthalten.
4. **Local Persistence:** eigene Pees und bewusst abgerufene fremde Inhalte, lokale Metadaten, Gültigkeit und Entfernung ungültiger Kopien. Für iOS sind SwiftData, eine getrennte Repository-Schnittstelle, deaktiviertes CloudKit und Backup-Ausschluss gemäß ADR-034 akzeptiert; Verschlüsselung und konkrete Migrationen bleiben offen.
5. **Location Services:** Berechtigungen, Standortbestimmung, geografische Entdeckung und Distanzberechnung.
6. **Identity & Security:** Identitäten, Schlüssel, Signaturen, Berechtigungsprüfung und Verschlüsselung. Noch nicht produktiv implementiert; keine eigenen Kryptografiealgorithmen.
7. **Peer-to-Peer Communication:** Discovery, Verbindungsaufbau, bewusster Inhaltsabruf, passive Replikation, Integritätsprüfung und Verfügbarkeit. Plattform-Hintergrundgrenzen früh prüfen.
8. **Backend Metadata Services:** minimale Metadaten-/Peer-Verzeichnisse, Verwaltungsinformationen, KeepAlive, Gültigkeits- und Widerrufsinformationen. Keine Nachrichteninhalte. ADR-035 akzeptiert Go, PostgreSQL/PostGIS, einen modularen Monolithen und REST/JSON mit OpenAPI sowie getrennte Container über Docker Compose. Eine technische Foundation ist vorhanden; fachliche Dienste sowie validierter Container-/Datenbankbetrieb fehlen.

## Heutiger Stand und Abweichungen

Der aktuelle iOS-Target ist ein einzelnes SwiftUI-App-Target. `Application/`, `Views/`, `Components/`, `Models/`, `Location/`, `Map/`, `Persistence/`, `MockData/` und `Theme/` bilden eine erste Dateiorganisation, aber noch keine formalen Xcode-Module. `PeeStore` bleibt ein sitzungsbasierter In-Memory-Store für gekennzeichnete Mockups. Das Swift-Domain-Model bleibt von SwiftData unabhängig; `PeeRepository` wird durch eine In-Memory- und eine lokale SwiftData-Implementierung erfüllt. Der SwiftData-Store ist nach ADR-034 lokal konfiguriert und CloudKit ist deaktiviert. Das Backup-Attribut wird technisch auf dem lokalen Testhost geprüft, nicht auf einem realen iOS-Gerät. Ein nativer Core-Location-Adapter ist über `LocationFixProviding` vom `LocationFixService` und der Domain-Policy getrennt; er fordert ausschließlich When-In-Use-Zugriff an und startet nutzerinitiierte Einmalanfragen. Die App-Konfiguration erzeugt den deutschen Berechtigungstext `NSLocationWhenInUseUsageDescription`. Die tatsächliche Messqualität und Berechtigungsabläufe wurden nicht auf einem iPhone geprüft. Bilder, KeepAlive und produktive Profilinformationen sind nicht implementiert.

Der lokale Text-Erstellungsablauf wird durch `PeeEditorModel` und `LocalPeeApplication` koordiniert: Nach einer aktiven Standortanfrage validiert das Domain Model den Fix erneut, anschließend wird ein eigenes Replikat über das gemeinsame Repository gespeichert. Eine installationslokale opake Testidentität und eine Kennung für unbestätigte Erstellung liegen im nach ADR-034 vom Backup ausgeschlossenen Store-Verzeichnis; sie sind kein Account und enthalten keinen Pee-Inhalt. Schlägt die Bestätigung nach einem möglichen Datenbankschreiben fehl, bleibt der Datensatz für Karte und Liste verborgen, bis ein expliziter erneuter Versuch ihn prüft. Lokale Detailansicht und terminaler Widerruf greifen über denselben Anwendungsdienst auf den Bestand zu. Globale Veröffentlichung und Gültigkeit werden nicht behauptet.

Die lokale Kartenansicht nutzt Apple MapKit als plattformspezifischen Kartendienst. Ihr eigener Vordergrund-Orientierungsdienst ist von der strengen Erstellungsfix-Policy getrennt, akzeptiert reduzierte Genauigkeit und stoppt bei inaktiver Karte oder geöffnetem Erstellungsdialog. Die Kartenprojektion filtert aus den Replikaten des `PeeRepository` ausschließlich eigene, nicht als widerrufen bekannte lokale Replikate für Testmarker; deren Gültigkeit wird nicht behauptet. Kartenanfragen an Apple sind keine Freigabe zur Übertragung von Pee-Inhalten an externe Dienste; eine solche Übertragung ist nicht implementiert. Backend-Discovery und globale Kartensichtbarkeit werden nicht vorweggenommen.

Nicht vorhanden: fachliche Backend-Dienste, Peer-Verzeichnis, P2P, produktive Authentifizierung, gerätegebundene Datenverschlüsselung, sichere Schlüsselverwaltung, produktive Gültigkeitszertifikate oder Synchronisierung. Android und gemeinsame Fach-/Protokollschicht existieren nicht. SwiftPM-Tests prüfen Domain, Anwendung, Kartenlogik, Core-Location-unabhängigen Standortdienst und dateibasierte SwiftData-Persistenz; es gibt kein Xcode-Testtarget. Siehe [`PROJECT_STATUS.md`](PROJECT_STATUS.md).

## Geplante vernetzte iOS-Fachlogik

Die freigegebenen Beschlüsse aus ADR-037 bis ADR-043 ergänzen das Zielbild, ohne heute implementiert zu sein:

- Unterhaltungen bestehen aus eigenständigen Antwort-Pees mit einem gemeinsamen 50-m-Ortsanker.
- Bewusste Abrufe erzeugen ausstehende Berechtigungs- und Downloadaufträge; der Sammelabruf nutzt einen festen Stichtag.
- Lokale Kopien können außerhalb des Ursprungsorts gelesen werden, werden aber von Gültigkeit, Widerruf, Blockierung und der sieben Tage lokalen Prüffrist getrennt verwaltet.
- Reaktionen sind abhängige Interaktionen, keine Pees und keine Kartenmarkierungen.
- Folgebeziehungen und bestätigte Verbindungen sind öffentliche beziehungsweise vom Nutzer eingeschränkte Metadaten; Blockierungen wirken beidseitig, löschen aber keine vorhandenen Kopien.
- Autorlebenszeichen und 180-Tage-Inaktivitätsfristen betreffen Gültigkeit, nicht den 50-m-Abrufort oder die siebentägige lokale Prüffrist.
- Unterstützung, Kosmetik und aggregierte Profilgestaltungsstatistik werden erst nach separater Plattform-, Datenschutz- und Backend-Ausarbeitung umgesetzt.

## Architekturübergreifende Anforderungen

Bei künftiger Arbeit sind Interoperabilität iOS/Android, Testbarkeit, Datenschutz und Metadatenminimierung, sichere lokale Speicherung, kontrollierte Kommunikation, Offline-Fähigkeit, Energieverbrauch, begrenzte mobile Hintergrundausführung, Wartbarkeit, sichere Fehlerbehandlung und Barrierefreiheit zu berücksichtigen. Keine dauerhaften Hintergrundverbindungen oder Serverdienste auf mobilen Plattformen voraussetzen. Die Auswirkungen auf Peer-Erreichbarkeit, Replikation und Author KeepAlive frühzeitig prototypisch untersuchen.

Die Produktphilosophie und passive Replikation (ADR-029) begrenzen technische Entwürfe. Bewusster Inhaltsabruf, Widerruf und keine zentrale Inhaltsdatenbank sind Architekturgrenzen, nicht allein UI-Eigenschaften.
