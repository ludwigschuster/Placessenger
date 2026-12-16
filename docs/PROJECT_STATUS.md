# Projektstatus – Bestandsaufnahme

**Erfasst:** 16. Dezember 2026. **Phase:** früher, navigierbarer iOS-UI-Prototyp; Übergang zu Local Core ist geplant, nicht beauftragt oder begonnen. Statusangaben beziehen sich auf den lokalen Git-Arbeitsbaum, nicht auf einen unveränderlichen Release-Commit.

## Tatsächlich vorhanden

- Native SwiftUI-App im Projekt `Placessenger.xcodeproj` mit ungewöhnlichem, JSON-artigem `project.xcproj`-Dateiformat; nicht `project.pbxproj`.
- Scheme/Target `Placessenger`; `xcodebuild -list -project Placessenger.xcodeproj` lief am Stichtag erfolgreich.
- Swift-Versionseinstellung 5.0; iOS Deployment Target 27.2; Device Family `1,2,7` (iPhone, iPad, weitere deklarierte Apple-Gerätefamilie). Bundle-ID `com.ludwigschusterpersonalteam.Placessenger` steht im Projektfile und ist hier nur Statusfakt, keine Aufforderung zur Änderung.
- SwiftUI, Observation, Foundation, CoreLocation und MapKit sind im Code. Keine Paketmanifest-/Package.resolved-/Pods-/Carthage-Dateien im Arbeitsbaum. `Playgrounds` wird in `ContentView.swift` importiert; der Repository-Stand allein klärt nicht, ob es aus der aktiven Xcode-Toolchain oder einer anderen Projektmechanik bereitgestellt wird.
- Ordner: `Views/`, `Components/`, `Models/`, `MockData/`, `Theme/`, `Assets.xcassets/`.
- Welcome-Ansicht und TabView mit Entdecken, Meine Pees und Profil; MapKit mit festem Berlin-Mitte-Demoausschnitt und lokalen Markern; Pee-Info-/Detailansicht mit lokal simulierter Abrufverzögerung; Erstellungsformular; In-Memory-Erstellung und lokaler Widerruf; Profil, Theme-Optionen und Designkomponenten.
- Mockdaten umfassen fremde und eigene Demo-Pees, Status-/Gültigkeitswerte und Platzhalter. `PeeStore` lebt nur während der App-Sitzung: keine Persistenz.
- Bildfunktion ist nur Platzhalter. Kein echter Upload, Standortzugriff, KeepAlive, Netzwerk, Backend, P2P, Authentifizierung oder Kryptografie gefunden.
- App-Icons Any/Dark/Tinted sind in Assets vorhanden; in dieser Aufgabe nicht verändert.

## Tests, Builds und Distribution

- Keine XCTest-/UI-Testdateien oder Testtargets im Repository gefunden. Scheme enthält einen Test-Action-Block, aber keine Testtarget-Referenz ist im gelesenen Scheme erkennbar.
- Ein früherer Archive-Build wurde in einer vorherigen Arbeitssitzung als erfolgreich berichtet; für diese Bestandsaufnahme wurde kein Build/Archive oder Simulatorstart ausgeführt.
- Xcode Cloud Manifest im Repository referenziert Target `Placessenger`; Workflows, Trigger, Zugangsdaten und erfolgreiche Runs sind dort nicht enthalten und daher nicht überprüfbar.
- Der Projektinhaber berichtet von echter iPhone-Installation über TestFlight und funktionierendem Deployment. Nicht unabhängig durch Repository oder diese Bestandsaufnahme verifiziert.
- Export Compliance: automatische Info.plist-Generierung aktiv. Kein `INFOPLIST_KEY_ITSAppUsesNonExemptEncryption` und kein tatsächlicher `ITSAppUsesNonExemptEncryption`-Eintrag ist in der aktuellen Projektkonfiguration dokumentiert. Siehe [`SECURITY.md`](SECURITY.md); in dieser Dokumentationsaufgabe nicht verändert.

## Git-/Konfigurationsstatus zum Beginn dieses Auftrags

Git-Root: dieses Verzeichnis. `git status --short` zeigte bereits vor den Dokumentationsänderungen gestagte Umbenennungen aus `Untitled Project` nach `Placessenger`, hinzugefügte App-Icon-Dateien und mehrere untracked Quellordner. Dies sind vorhandene Benutzer-/Arbeitsbaumänderungen und wurden nicht zurückgesetzt. Xcode-Projektdatei selbst war im Status als Rename mit zusätzlichen unstaged Änderungen markiert. Keine Aussage über deren Urheberschaft.

## Einschränkungen und Risiken

- Deployment Target 27.2 ist wesentlich neuer als die im früheren Produktwunsch genannte iOS-17-Untergrenze; Kompatibilität ist nicht zugesichert.
- Kein Testbestand und keine persistente/fachliche Produktionslogik.
- Keine echte Location-, Netzwerk-, P2P-, Backend- oder Kryptografie-Sicherheitsprüfung nötig für die Mock-Demo; alles davon bleibt geplant.
- Metadaten, Identität, Offline- und Löschverhalten sind architektonisch offen.
- TestFlight-/Xcode-Cloud-Berichte und tatsächliche App-Store-Validierung nicht aus Repository belegt.

## Nächster sinnvoller Schritt

Vor **Local Core** die offenen Entscheidungen zu Domänenmodell, lokaler Persistenz und Backup-Verhalten mit dem Projektinhaber klären; danach kleine testbare Schritte und automatisierte Tests planen. Keine Local-Core-Implementierung ist Bestandteil der vorliegenden Dokumentationsaufgabe.
