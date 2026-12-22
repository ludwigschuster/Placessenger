# Projektstatus – Bestandsaufnahme

**Aktualisiert:** 22. Dezember 2026. **Phase:** Das in ADR-032 freigegebene Pee Domain Model und die vorläufige Standortfix-Policy aus ADR-033 sind nativ in Swift umgesetzt und lokal validiert. Der UI-Prototyp verwendet sie weiterhin mit ausdrücklich simulierten Abläufen; echte Standorterfassung und dauerhafte lokale Speicherung sind nicht implementiert.

## Tatsächlich vorhanden

- Native SwiftUI-App im Projekt `ios/Placessenger.xcodeproj` mit ungewöhnlichem, JSON-artigem `project.xcproj`-Dateiformat; nicht `project.pbxproj`.
- Scheme/Target `Placessenger`; `xcodebuild -list -project ios/Placessenger.xcodeproj` erkennt nach der Verschiebung Target, Scheme und Konfigurationen.
- Swift-Versionseinstellung 5.0; iOS Deployment Target 27.2; Device Family `1,2,7` (iPhone, iPad, weitere deklarierte Apple-Gerätefamilie). Bundle-ID `com.ludwigschusterpersonalteam.Placessenger` steht im Projektfile und ist hier nur Statusfakt, keine Aufforderung zur Änderung.
- SwiftUI, Observation, Foundation, CoreLocation und MapKit sind im Code. `ios/Package.swift` enthält ein separates SwiftPM-Testtarget für die reine Pee-Domain; es gibt kein Xcode-Testtarget und keine Package.resolved-/Pods-/Carthage-Abhängigkeiten. `Playgrounds` wird in `ContentView.swift` importiert; der Repository-Stand allein klärt nicht, ob es aus der aktiven Xcode-Toolchain oder einer anderen Projektmechanik bereitgestellt wird.
- Ordner: `Views/`, `Components/`, `Models/`, `MockData/`, `Theme/`, `Assets.xcassets/`.
- Welcome-Ansicht und TabView mit Entdecken, Meine Pees und Profil; MapKit mit festem Berlin-Mitte-Demoausschnitt und lokalen Markern; Pee-Info-/Detailansicht mit lokal simulierter Abrufverzögerung; Erstellungsformular; In-Memory-Erstellung und lokaler Widerruf; Profil, Theme-Optionen und Designkomponenten.
- Mockdaten umfassen fremde und eigene Demo-Pees, Status-/Gültigkeitswerte und Platzhalter. `PeeStore` lebt nur während der App-Sitzung: keine Persistenz.
- Bildfunktion ist nur Platzhalter. Kein echter Upload, Standortzugriff, KeepAlive, Netzwerk, Backend, P2P, Authentifizierung oder Kryptografie gefunden.
- App-Icons Any/Dark/Tinted sind in Assets vorhanden; in dieser Aufgabe nicht verändert.
- Monorepo-Entscheidung und native Toolchains siehe ADR-031; `android/`, `backend/`, `infra/` und `scripts/` enthalten nur Platzhalter.
- Das in ADR-032 freigegebene Domain Model ist unter `ios/Placessenger/Models/Pee.swift` umgesetzt: getrennte Metadaten und Textinhalt, optionale Titel, opake Pee-/Autoren-IDs, validierte Koordinaten und Standortfix-Qualität, unveränderliche Veröffentlichung, autorisierter terminaler Widerruf sowie ein separates Modell für lokale Replikate.
- ADR-033 legt vorläufig höchstens 25 m horizontale Unsicherheit und 10 s Fix-Alter zum Veröffentlichungszeitpunkt fest; 5 m sind ein Zielwert. Auf einen geeigneten Fix darf höchstens 20 s gewartet werden. Diese Standortfix-Regeln sind ausdrücklich unabhängig von Discovery-Radius, Pee-Gültigkeitsdauer und KeepAlive-Fristen; sie müssen auf realen Geräten technisch validiert werden.
- `PeeStore` und `PeePreview` bilden weiterhin eine sitzungsbasierte Demo-Projektion. Beispielorte, Autorennamen und Gültigkeitsfristen sind simuliert; der Autorenbezeichner wird nicht dauerhaft gespeichert. Die UI zeigt ausdrücklich, dass der aktuelle Standort weder ermittelt noch gespeichert wird.
- Die fachliche Validierung der Fix-Messwerte und -Zeitpunkte ist implementiert. Core-Location-Berechtigung, reduzierte Genauigkeit, tatsächliche Messanforderung/Wiederholung, 20-Sekunden-Timeout und verständliche UI-Rückmeldung sind noch nicht integriert; die aktuelle Formular-Erstellung bleibt ausdrücklich simuliert. Persistenztechnologie/Backup-Verhalten bleibt offen, daher gibt es keine dauerhafte Pee-Speicherung. Es gibt keine neue Discovery-, Netzwerk-, Backend- oder P2P-Funktion.

## Tests, Builds und Distribution

- Nach der Migration wurde die VS-Code-Aufgabe `iOS: Build` mit Xcode 27.3 für `generic/platform=iOS Simulator` ausgeführt: `BUILD SUCCEEDED`. Dies belegt weder einen Simulatorstart noch fachliche oder visuelle Korrektheit.
- Abschließender CLI-Build am 22. Dezember 2026 mit Xcode 27.3 (Build 27C47): `xcodebuild -project ios/Placessenger.xcodeproj -scheme Placessenger -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/Placessenger-VSCode" build` – `BUILD SUCCEEDED`. Xcode meldete, dass App-Intents-Metadaten mangels AppIntents-Framework-Abhängigkeit nicht extrahiert wurden. Kein Simulatorstart oder Gerätetest wurde damit durchgeführt.
- Native Swift-Unit-Tests: `swift test --package-path ios --scratch-path "$HOME/Library/Developer/Xcode/DerivedData/PeeDomainTests"` – **9 Tests bestanden, 0 fehlgeschlagen**. Das eigenständige SwiftPM-Testtarget verwendet dieselbe Domain-Quelldatei wie die App; das vorhandene Xcode-Projekt/Deployment wurde dafür nicht geändert.
- Nach der Ergänzung von ADR-033 erneut ausgeführt: `swift test --package-path ios --scratch-path "$HOME/Library/Developer/Xcode/DerivedData/PeeDomainTests"` – **14 Tests bestanden, 0 fehlgeschlagen**. Darunter Grenztests für 25 m und 10 s, Zurückweisung darüber hinaus sowie die Abgrenzung des 5-m-Zielwerts.
- Nativer iOS-Build nach der Policy-Änderung erneut ausgeführt: `xcodebuild -project ios/Placessenger.xcodeproj -scheme Placessenger -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/Placessenger-VSCode" build` – **BUILD SUCCEEDED**. Kein Simulatorstart oder Gerätetest; die 20-Sekunden-Erfassung und Core-Location-Fehlerbehandlung wurden dadurch nicht geprüft.
- Die VS-Code-Aufgabe `iOS: Open Xcode` öffnete das Projekt am neuen Pfad. Nach dem Schließen einer Meldung zum alten Workspace durch den Projektinhaber zeigte Xcode Projektstruktur, Swift-Quelltext und Scheme `Placessenger`.
- Im Xcode-Projekt ist weiterhin kein XCTest-/UI-Testtarget eingerichtet; die Domain-Unit-Tests laufen separat über SwiftPM. UI-Tests wurden nicht ausgeführt.
- Ein früherer Archive-Build wurde in einer vorherigen Arbeitssitzung als erfolgreich berichtet; ein Archive oder Simulatorstart wurde im Rahmen der Migration bislang nicht ausgeführt.
- **Xcode Cloud und TestFlight nach der Pfadverschiebung ausdrücklich noch nicht validiert.** Das Xcode-Cloud-Manifest im Repository referenziert Target `Placessenger`; Workflows, Trigger, Zugangsdaten und erfolgreiche Runs sind dort nicht enthalten. Workflowpfade, App-Store-Connect-Zuordnung, Cloud-Build und ein freigegebener TestFlight-Lauf müssen noch gemeinsam mit dem Projektinhaber geprüft werden.
- Der Projektinhaber berichtet von echter iPhone-Installation über TestFlight und funktionierendem Deployment. Nicht unabhängig durch Repository oder diese Bestandsaufnahme verifiziert.
- Export Compliance: automatische Info.plist-Generierung aktiv. Kein `INFOPLIST_KEY_ITSAppUsesNonExemptEncryption` und kein tatsächlicher `ITSAppUsesNonExemptEncryption`-Eintrag ist in der aktuellen Projektkonfiguration dokumentiert. Siehe [`SECURITY.md`](SECURITY.md); in dieser Dokumentationsaufgabe nicht verändert.

## Git-/Konfigurationsstatus

Die vom Projektinhaber abgenommene Monorepo-Migration verschiebt den bestehenden iOS-Prototyp und ergänzt Repository-Struktur, VS-Code-Aufgaben sowie Entwicklungsregeln. ADR-032 und ADR-033 dokumentieren das freigegebene Pee Domain Model und die vorläufige Standortfix-Policy; die native Domain-Validierung und Tests sind implementiert. Die bestehende visuelle Gestaltung und Xcode-Projekt-/Deployment-Konfiguration wurden nicht grundlegend geändert. Echte Standorterfassung, dauerhafte lokale Speicherung und Backup-Verhalten bleiben ausstehend.

## Einschränkungen und Risiken

- Deployment Target 27.2 ist wesentlich neuer als die im früheren Produktwunsch genannte iOS-17-Untergrenze; Kompatibilität ist nicht zugesichert.
- Keine dauerhafte lokale Speicherung, echte Standorterfassung, Account-/Authentisierungsidentität oder Gültigkeitsverifikation; der aktuelle Erstellungsablauf bleibt simuliert. ADR-033-Grenzwerte sind noch nicht auf realen Geräten validiert.
- Keine echte Location-, Netzwerk-, P2P-, Backend- oder Kryptografie-Sicherheitsprüfung nötig für die Mock-Demo; alles davon bleibt geplant.
- Metadaten, Identität, Offline- und Löschverhalten sind architektonisch offen.
- TestFlight-/Xcode-Cloud-Berichte und tatsächliche App-Store-Validierung nicht aus Repository belegt.

## Nächster sinnvoller Schritt

Nächster Schritt: Core-Location-Adapter entsprechend ADR-033 ergänzen und Berechtigungs-, reduzierte Genauigkeits-, Wiederholungs-, Timeout- und UI-Erhaltungsfälle auf realen Geräten prüfen. Persistenz-/Backup-Verhalten bleibt eine separate offene Entscheidung. **Xcode Cloud und TestFlight sind für die Domain-Implementierung weiterhin nicht validiert.**
