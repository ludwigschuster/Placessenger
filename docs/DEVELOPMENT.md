# Entwicklung und Zusammenarbeit

## Entwicklungsumgebung und Workflow

Visual Studio Code mit GitHub Copilot ist die zentrale Agentenumgebung; Xcode und Android Studio bleiben die nativen Entwicklungsumgebungen. iOS verwendet Swift/SwiftUI, die zukünftige Android-App soll nativ mit Kotlin entstehen. VS-Code-Agentenzugriff, Swift-Codegenerierung und Simulator-Build wurden am 22. Dezember 2026 technisch validiert; die erfolgreiche VS-Code-Validierung wurde vom Projektinhaber bestätigt. Ein Simulator-Build ist kein funktionaler oder TestFlight-Nachweis.

1. Produkt- und Architekturentscheidungen mit dem Entwickler abstimmen und im Repository dokumentieren.
2. Copilot in VS Code mit einer abgegrenzten Implementierung beauftragen.
3. Implementierung und geeignete Builds/Tests ausführen; Ergebnisse und Einschränkungen dokumentieren.
4. Der Entwickler prüft das Ergebnis in Xcode beziehungsweise Android Studio und beauftragt nötige Korrekturen.
5. Nach Abnahme und ausdrücklicher Freigabe versionieren. Push, Merge und Deployment benötigen eigene Freigabe.

## Voraussetzungen und Xcode

Das Projekt benötigt eine Xcode-Version, die das vorhandene `project.xcproj`-Format und die aktuellen Build-Einstellungen versteht. Verifizierte Toolchain bei der Migration: Xcode 27.3. Projektdatei: `ios/Placessenger.xcodeproj/project.xcproj`; Scheme und Target: `Placessenger`; Build-Konfigurationen: Debug und Release. Die aktive Installation kann lokal abweichen.

Das konfigurierte iOS Deployment Target ist 27.2 (nicht iOS 17). Gerätfamilie laut Projekt: `1,2,7`. Swift-Versionseinstellung: 5.0. Das Projekt hat kein `Package.resolved`, Podfile oder Cartfile. `ios/Package.swift` stellt getrennte Domain-, Anwendungs-, Persistenz-, Standort- und Kartentargets sowie ein SwiftPM-Testtarget bereit; `Playgrounds`-Import in `ContentView.swift` muss bei Toolchain-Wechsel verifiziert werden. Das Xcode-App-Target verwendet Folder-Membership für `Placessenger`; neue Swift-Quelldateien in diesem Ordner benötigen daher keine manuelle Quelldateiliste.

Die iOS-App-Konfiguration generiert ihre Info.plist. Der `INFOPLIST_KEY_NSLocationWhenInUseUsageDescription`-Buildsetting-Eintrag enthält den deutschen Zwecktext für Kartenorientierung und aktive Erstellung eines Pee. Es wird keine dauerhafte oder Hintergrundberechtigung angefordert. Nach einer Änderung der Projektkonfiguration zuerst `xcodebuild -list -project ios/Placessenger.xcodeproj` ausführen und danach die betroffene Build-Konfiguration prüfen.

## Build und Simulator

```sh
xcodebuild -list -project ios/Placessenger.xcodeproj
xcodebuild -project ios/Placessenger.xcodeproj -scheme Placessenger -configuration Debug -destination 'generic/platform=iOS Simulator' build
```

In VS Code den Repository-Stamm öffnen und über **Terminal → Run Task** `iOS: Build` oder `iOS: Open Xcode` wählen. Der Build verwendet Xcodes DerivedData außerhalb des Repositorys. Die Swift-Erweiterung wird lediglich empfohlen und nicht automatisch installiert.

Für Xcode GUI: `ios/Placessenger.xcodeproj` öffnen, Scheme `Placessenger`, verfügbares Gerät wählen und Run. Physische Geräte: in Xcode Zielgerät/Scheme wählen und vorhandene Signing-Konfiguration nutzen. Signing, Provisioning, Team und Bundle-ID nicht ohne ausdrücklichen Auftrag ändern. Ein tatsächlicher Gerätelauf ist nicht durch diese Dokumentation verifiziert.

Archive werden mit Scheme `Placessenger`, Konfiguration Release und Archive Action des Schemes erstellt. Ein erfolgreiches Archive ist keine App-Store-Connect-Validierung. Keine Distribution ohne Freigabe.

## Tests

Das Xcode-Projekt besitzt kein XCTest-/UI-Testtarget; der Scheme-Testabschnitt allein belegt keine ausführbaren Xcode-Tests. Domain-, Anwendungs-, Karten-, Location-Service- und dateibasierte Persistenztests laufen separat über SwiftPM: `swift test --package-path ios --scratch-path <Buildverzeichnis-außerhalb-des-Repositories>`. Standortdiensttests verwenden einen simulierten Provider und einen kontrollierbaren Timeout-Scheduler; Kartentests verwenden einen simulierten Orientierungsanbieter. Simulierte Koordinaten gehören ausschließlich in Tests/Previews oder als ausdrücklich vorgegebene Simulatorpositionen. Simulator-/SwiftPM-Tests beweisen weder echte GPS-Qualität, Kartengesten und Kartendatenfehler noch vollständige Berechtigungsabläufe auf einem iPhone. Persistenztests verwenden temporäre Testverzeichnisse außerhalb des Repositorys; der App-Store-Pfad ist `Application Support/Placessenger/SensitivePees/Pees.store`, wie in ADR-034 festgelegt. Vor Änderungen an Xcode-Testtargets zuerst Projektformat und Projektmechanik prüfen; dokumentiere jeden tatsächlich ausgeführten Test. Backup-Attribute in lokalen Tests ersetzen keine Geräte-/Backup-Validierung.

## Git-Workflow

Feature-Branches und kleine, prüfbare Änderungen bevorzugen. Commit, Push, Pull Request und Merge nur nach jeweiliger Freigabe. Remote-Branch-Protection und Repository-Policies sind aus dem lokalen Arbeitsbaum nicht verifizierbar.

### Commit-Standard und Auftragsabschluss

Commit-Überschriften sind englisch und folgen `type(scope): concise description`. Geeignete Typen sind `feat`, `fix`, `docs`, `refactor`, `test`, `build`, `ci`, `chore`, `perf` und `security`; mögliche Scopes sind `ios`, `android`, `backend`, `domain`, `persistence`, `map`, `infra`, `security`, `docs` und `repo`. Die Überschrift beschreibt den tatsächlichen Inhalt; generische Meldungen wie `Update files` oder `Fix stuff` sind ungeeignet.

Jeder wesentliche Implementierungs-Commit enthält zusätzlich einen aussagekräftigen englischen Body. Er beschreibt, soweit relevant, Ausgangssituation/Motivation, Änderungen und technische Auswirkungen, akzeptierte ADRs, tatsächlich erfolgreiche Tests/Builds, nicht ausgeführte Prüfungen, bekannte Einschränkungen und gegebenenfalls Migrations- oder Deployment-Schritte. Keine unbelegten Behauptungen und keine unnötigen Dateiaufzählungen. Für kleine, eindeutig verständliche Änderungen kann eine aussagekräftige Überschrift genügen. Autorenschaft und vorhandene Co-Author-Metadaten bleiben korrekt; veröffentlichte Commits werden nicht umgeschrieben, Force-Push und eigenmächtiges Rebase veröffentlichter Historie sind ausgeschlossen.

Ein Entwicklungsauftrag ist nicht automatisch mit Code und Tests abgeschlossen. Der Abschlussbericht nennt Branch, Implementierungs-, Test-, Commit-, Merge- und Push-Status, Sauberkeit des Arbeitsbaums und gegebenenfalls ausstehende Abnahme. Ist Abnahme erforderlich, erfolgt vorher kein Commit oder Merge; danach werden ausdrücklich beauftragte Schritte kontrolliert ausgeführt und überprüft. Vor dem nächsten Entwicklungsauftrag muss der Ausgangsstand gesichert und nachvollziehbar sein.

## Backend-Foundation

Go `1.27.5` ist für die technische Foundation festgelegt; PostgreSQL/PostGIS und Compose-Konfiguration sowie Architektureinschränkungen stehen in [`infra/README.md`](../infra/README.md). Go-Build, Tests, Konfiguration und Endpunkte sind in [`backend/README.md`](../backend/README.md) beschrieben. Die VS-Code-Tasks `Backend: Test`, `Backend: Build`, `Backend: Compose config`, `Backend: Container build`, `Backend: Start`, `Backend: Stop`, `Backend: Logs` und `Backend: Healthcheck` setzen lokal verfügbare Programme voraus; der Healthcheck-Task verwendet den Standardport 8080. Go- und Swift-Erweiterungen sind nur Empfehlungen, keine nachgewiesenen Installationen. Keine Container-, Datenbank- oder Synology-Validierung ohne tatsächlichen Lauf behaupten.

## Xcode Cloud und TestFlight

`ios/Placessenger.xcodeproj/xcshareddata/xcodecloud/manifest.json` nennt das Target `Placessenger`. Lokale Workflow-YAML/Definitionen und konkrete Cloud-Runs sind nicht vorhanden. Der Entwickler berichtet am 24. Dezember 2026 folgende Xcode-Cloud-Konfiguration:

- Automatische Builds starten ausschließlich bei Änderungen auf `main` innerhalb von `ios/`; manuelle Builds sind auf beliebigen Branches möglich.
- Die iOS-Build-Aktion bleibt bestehen; die macOS- und visionOS-Build-Aktionen wurden entfernt.
- Automatische TestFlight-Nachaktionen sind nicht eingerichtet.

Die Konfiguration wurde nicht unabhängig eingesehen; insbesondere steht die praktische Validierung der neuen Startbedingungen aus. Auch die Entfernung einer versionierten Datei unter `ios/` kann bei einem Push nach `main` von der Pfadbedingung erfasst werden. Ein Cloud-Build oder TestFlight-Lauf erfolgt nicht manuell ohne separate Freigabe. Keine Workflow-, Signing- oder Distributionseinstellung ohne Auftrag verändern.

Der lokale Testablauf ist auch in Release enthalten und nur für nicht vertrauliche Inhalte bestimmt. Vor einem internen TestFlight-Test sind bestehende Signing-/Provisioning-Zuordnung, Version/Buildnummer, Workflowpfade, Export Compliance und App-Store-Connect-Voraussetzungen durch den Projektinhaber zu prüfen. Ein unsignierter Release-Build belegt weder ein Archive noch eine erfolgreiche Upload-, Apple- oder TestFlight-Validierung; ein Upload wurde nicht durchgeführt.

## Versionsmanagement

Placessenger orientiert sich an Semantic Versioning mit dem Format `MAJOR.MINOR.PATCH`:

- Versionen vor `1.0.0` kennzeichnen Entwicklungs- und Testversionen; `1.0.0` ist für die erste produktiv nutzbare öffentliche Veröffentlichung vorgesehen.
- `MINOR` wird bei wesentlichen neuen Funktionen und Entwicklungsmeilensteinen erhöht, `PATCH` bei Fehlerkorrekturen und kleineren Verbesserungen. Nicht jeder Commit und nicht jeder Build benötigt eine neue fachliche Version.
- Bei Abschluss eines Entwicklungsmeilensteins schlägt der Agent eine geeignete fachliche Version vor und wartet auf die Freigabe des Projektinhabers. Er erhöht Versionsnummern nicht eigenmächtig; Änderungen an der Xcode-Version benötigen einen ausdrücklichen Auftrag.
- Technische Buildnummern sind von der fachlichen Version getrennt und werden bei Xcode-Cloud-Builds weiterhin automatisch durch Xcode Cloud vergeben. Die lokal konfigurierte Buildnummer belegt nicht die Nummer eines Cloud-Builds.
- Die nachvollziehbaren Meilensteine stehen im [`CHANGELOG.md`](../CHANGELOG.md). Historische Versionen, Veröffentlichungsdaten und Buildnummern werden nicht nachträglich erfunden.

### Plattformübergreifende Grundsätze

- Die fachliche Versionsnummer beschreibt den Funktionsumfang des Produkts und ist grundsätzlich plattformunabhängig. iOS und Android verwenden dieselbe Versionssystematik und orientieren sich an denselben fachlichen Entwicklungsmeilensteinen.
- Unterschiedliche Entwicklungsstände sind zulässig. Android darf bereits unter iOS validierte Meilensteine schneller nachholen und nicht veröffentlichte Zwischenversionen überspringen.
- Eine Produktversion darf für eine Plattform erst vergeben werden, wenn der dafür definierte Funktionsumfang dort tatsächlich implementiert und ausreichend getestet ist. Die Freigabe durch den Projektinhaber bleibt erforderlich.
- Plattformen verwalten ihre technischen Buildnummern unabhängig voneinander. Plattformspezifische Fehlerkorrekturen dürfen zu unterschiedlichen Patch-Versionen führen.
- Das zentrale [`CHANGELOG.md`](../CHANGELOG.md) dokumentiert plattformübergreifende sowie iOS- und Android-spezifische Änderungen nachvollziehbar und kennzeichnet ihren jeweiligen Geltungsbereich.
- Backend und Kommunikationsprotokolle sind nicht automatisch an die Versionsnummer der mobilen Apps gebunden; ihre Versionierung wird bei Bedarf separat definiert.

Der erste funktionierende lokale Prototyp soll fachlich als `0.1.0` eingeordnet werden; die technische Umstellung ist noch nicht freigegeben. Im iOS-Projekt sind weiterhin Marketing-Version `1.0` und lokale Buildnummer `1` konfiguriert. `1.0` wurde laut Projektinhaber für das frühere UI-Mockup verwendet und ist kein Nachweis einer produktiven öffentlichen Veröffentlichung. Die SwiftData-Schemaversion ist unabhängig von der fachlichen App-Version.

Vor einer möglichen Umstellung auf `0.1.0` muss der Projektinhaber in App Store Connect prüfen, ob `1.0` ausschließlich in TestFlight verwendet oder bereits für den App Store freigegeben beziehungsweise ein Versionstrain geschlossen wurde. Apple verlangt für eine neue App-Store-Version eine aufsteigende Versionsnummer; die Zulässigkeit eines niedrigeren TestFlight-Builds ist für den konkreten App-Eintrag nicht lokal nachgewiesen. Das numerische Format `0.1.0` allein garantiert keine Annahme. Der Projektinhaber prüft außerdem bestehende Builds, die nächste Cloud-Buildnummer und die eindeutige Kombination aus App-Version und Buildnummer. Bestehende TestFlight-Installationen und lokale Daten dürfen nicht ohne Prüfung beziehungsweise ausdrückliche Freigabe entfernt werden: Die lokalen Pees sind vom Backup ausgeschlossen und können bei Deinstallation verloren gehen. Ein neuer Cloud-Build oder eine Verteilung erfolgt nur nach separater Freigabe.

Quellen: [Apple: App-Version](https://developer.apple.com/documentation/bundleresources/information-property-list/cfbundleshortversionstring), [neue App-Store-Version](https://developer.apple.com/help/app-store-connect/update-your-app/create-a-new-version/) und [Xcode-Cloud-Buildnummern](https://developer.apple.com/documentation/xcode/setting-the-next-build-number-for-xcode-cloud-builds).

## Secrets und Projektdateien

Secrets/Token/Schlüssel gehören nicht ins Git; nutze freigegebene lokale/CI Secret-Verwaltung und logge keine sensiblen Inhalte.

Die Projektdatei heißt `project.xcproj` und ist kein klassisches `project.pbxproj`. Erst Dateiformat und Git-Status lesen. Projektkonfiguration ist geschützt: Änderungen nur bei ausdrücklichem Bedarf, direkt danach `xcodebuild -list -project ios/Placessenger.xcodeproj`, dann betroffene Konfiguration bauen. Bei Fehlern abbrechen, gezielt und ohne Übernahme fremder Änderungen rückgängig machen. Keine destruktiven Git-Befehle, automatischen Commits, Pushes, Merges, Signing- oder Xcode-Cloud-Änderungen.
