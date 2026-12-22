# Entwicklung und Zusammenarbeit

## Entwicklungsumgebung und Workflow

Visual Studio Code mit GitHub Copilot ist die zentrale Agentenumgebung; Xcode und Android Studio bleiben die nativen Entwicklungsumgebungen. iOS verwendet Swift/SwiftUI, die zukünftige Android-App soll nativ mit Kotlin entstehen. VS-Code-Agentenzugriff, Swift-Codegenerierung und Simulator-Build wurden am 22. Dezember 2026 technisch validiert; die erfolgreiche VS-Code-Validierung wurde vom Projektinhaber bestätigt. Ein Simulator-Build ist kein funktionaler oder TestFlight-Nachweis.

1. Produkt- und Architekturentscheidungen mit dem Projektinhaber abstimmen und im Repository dokumentieren.
2. Copilot in VS Code mit einer abgegrenzten Implementierung beauftragen.
3. Implementierung und geeignete Builds/Tests ausführen; Ergebnisse und Einschränkungen dokumentieren.
4. Projektinhaber prüft das Ergebnis in Xcode beziehungsweise Android Studio und beauftragt nötige Korrekturen.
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

## Xcode Cloud und TestFlight

`ios/Placessenger.xcodeproj/xcshareddata/xcodecloud/manifest.json` nennt das Target `Placessenger`. Lokale Workflow-YAML/Definitionen, Trigger und konkrete Cloud-Runs sind nicht vorhanden. Nach der Verschiebung muss der Projektinhaber die Xcode-Cloud-Workflowpfade und die App-Store-Connect-Zuordnung prüfen und einen freigegebenen Cloud-Build beziehungsweise TestFlight-Lauf gemeinsam validieren. Die frühere Einrichtung wurde berichtet, aber nicht unabhängig verifiziert. Keine Workflow-, Signing- oder Distributionseinstellung ohne Auftrag verändern.

Der lokale Testablauf ist auch in Release enthalten und nur für nicht vertrauliche Inhalte bestimmt. Vor einem internen TestFlight-Test sind bestehende Signing-/Provisioning-Zuordnung, Version/Buildnummer, Workflowpfade, Export Compliance und App-Store-Connect-Voraussetzungen durch den Projektinhaber zu prüfen. Ein unsignierter Release-Build belegt weder ein Archive noch eine erfolgreiche Upload-, Apple- oder TestFlight-Validierung; ein Upload wurde nicht durchgeführt.

## Versionen, Secrets und Projektdateien

Aktuell konfiguriert: Marketing-Version 1.0, Buildnummer 1. Diese Werte nicht ohne Auftrag ändern. Secrets/Token/Schlüssel gehören nicht ins Git; nutze freigegebene lokale/CI Secret-Verwaltung und logge keine sensiblen Inhalte.

Die Projektdatei heißt `project.xcproj` und ist kein klassisches `project.pbxproj`. Erst Dateiformat und Git-Status lesen. Projektkonfiguration ist geschützt: Änderungen nur bei ausdrücklichem Bedarf, direkt danach `xcodebuild -list -project ios/Placessenger.xcodeproj`, dann betroffene Konfiguration bauen. Bei Fehlern abbrechen, gezielt und ohne Übernahme fremder Änderungen rückgängig machen. Keine destruktiven Git-Befehle, automatischen Commits, Pushes, Merges, Signing- oder Xcode-Cloud-Änderungen.
