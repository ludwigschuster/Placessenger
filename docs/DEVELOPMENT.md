# Entwicklung und Zusammenarbeit

## Voraussetzungen und Xcode

Das Projekt benötigt eine Xcode-Version, die das vorhandene `project.xcproj`-Format und die aktuellen Build-Einstellungen versteht. Verifizierte Toolchain bei dieser Bestandsaufnahme: Xcode 27.3. Projektdatei: `Placessenger.xcodeproj/project.xcproj`; Scheme und Target: `Placessenger`; Build-Konfigurationen: Debug und Release. Die aktive Installation kann lokal abweichen. `xcodebuild -list -project Placessenger.xcodeproj` war am 16.12.2026 erfolgreich.

Das konfigurierte iOS Deployment Target ist 27.2 (nicht iOS 17). Gerätfamilie laut Projekt: `1,2,7`. Swift-Versionseinstellung: 5.0. Abhängigkeiten: keine Package.resolved-/Package.swift-/Podfile-/Cartfile-Datei gefunden; `Playgrounds`-Import in `ContentView.swift` muss bei Toolchain-Wechsel verifiziert werden.

## Build und Simulator

```sh
xcodebuild -list -project Placessenger.xcodeproj
xcodebuild -project Placessenger.xcodeproj -scheme Placessenger -configuration Debug -destination 'generic/platform=iOS Simulator' build
```

Für Xcode GUI: Projekt öffnen, Scheme `Placessenger`, verfügbares Gerät wählen und Run. Physische Geräte: in Xcode Zielgerät/Scheme wählen und vorhandene Signing-Konfiguration nutzen. Signing, Provisioning, Team und Bundle-ID nicht ohne ausdrücklichen Auftrag ändern. Ein tatsächlicher Gerätelauf ist nicht durch diese Dokumentation verifiziert.

Archive werden mit Scheme `Placessenger`, Konfiguration Release und Archive Action des Schemes erstellt. Ein erfolgreiches Archive ist keine App-Store-Connect-Validierung. Keine Distribution ohne Freigabe.

## Tests

Im Repository wurden keine Testdateien/Testtargets gefunden. Der Scheme-Testabschnitt allein belegt keine ausführbaren Tests. Vor neuen Tests/Targets erst Umfang und Projektmechanik prüfen; dokumentiere jeden tatsächlich ausgeführten Test.

## Git-Workflow (Vorschlag)

1. Anforderungen und Architektur mit dem Projektinhaber klären.
2. Anforderungen und gegebenenfalls ADRs dokumentieren.
3. Feature-Branch verwenden, sofern keine abweichende Repository-Regel vorliegt.
4. Kleine Implementierung, relevante automatisierte Tests, Build und Review.
5. Commit/Push nur nach Freigabe; Pull Request/Merge nach Freigabe.
6. Xcode Cloud nach bestehendem Workflow ausführen, anschließend freigegeben TestFlight und praktischen Gerätetest.

Dies ist ein Vorschlag. Es wurde keine GitHub-Branch-Protection oder Repository-Policy im lokalen Arbeitsbaum gefunden; Remote-Einstellungen sind nicht verifizierbar.

## Xcode Cloud und TestFlight

`Placessenger.xcodeproj/xcshareddata/xcodecloud/manifest.json` nennt das Target `Placessenger`. Lokale Workflow-YAML/Definitionen, Trigger und konkrete Cloud-Runs sind nicht vorhanden. Der Projektinhaber berichtet, Xcode Cloud und TestFlight seien eingerichtet und funktionierten; das ist lokal nicht verifizierbar. Keine Workflow- oder Distributionseinstellung ohne Auftrag verändern.

## Versionen, Secrets und Projektdateien

Aktuell konfiguriert: Marketing-Version 1.0, Buildnummer 1. Diese Werte nicht ohne Auftrag ändern. Secrets/Token/Schlüssel gehören nicht ins Git; nutze freigegebene lokale/CI Secret-Verwaltung und logge keine sensiblen Inhalte.

Die Projektdatei heißt `project.xcproj` und ist kein klassisches `project.pbxproj`. Erst Dateiformat und Git-Status lesen. Projektkonfiguration ist geschützt: Änderungen nur bei ausdrücklichem Bedarf, direkt danach `xcodebuild -list`, dann betroffene Konfiguration bauen. Bei Fehlern abbrechen, gezielt und ohne Übernahme fremder Änderungen rückgängig machen. Keine destruktiven Git-Befehle, automatischen Commits, Pushes, Merges, Signing- oder Xcode-Cloud-Änderungen.
