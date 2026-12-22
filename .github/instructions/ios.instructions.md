---
applyTo: "ios/**"
---

# iOS

- Dieser Bereich enthält den bestehenden nativen Swift-/SwiftUI-Prototyp; Xcode bleibt die native Entwicklungsumgebung.
- Build vom Repository-Stamm: `xcodebuild -project ios/Placessenger.xcodeproj -scheme Placessenger -configuration Debug -destination 'generic/platform=iOS Simulator' build`. Alternativ die VS-Code-Aufgabe `iOS: Build` verwenden.
- Das Xcode-Projekt hat kein Test-Target; Domain- und dateibasierte Persistenz-Unit-Tests laufen separat über SwiftPM unter `ios/` (`swift test --package-path ios`). Keine Projektkonfiguration nur zum Einbinden dieser Tests ändern.
- Lokale Pee-Persistenz folgt ADR-034: SwiftData ausschließlich hinter `PeeRepository`, CloudKit explizit aus, sensible Daten unter Application Support mit `isExcludedFromBackup`; das ist keine Verschlüsselung. Domain-Typen bleiben frei von SwiftData, SwiftUI und Core Location.
- Projektformat `project.xcproj`, relative Referenzen und Benutzeränderungen erhalten. Signing, Bundle-ID, Provisioning, Capabilities, Entitlements, Versionen, Icons und Deployment nur auf ausdrücklichen Auftrag ändern.
- Fachliche Versionsnummern gemäß `docs/DEVELOPMENT.md` an gemeinsamen Meilensteinen ausrichten, nur bei auf iOS implementiertem und ausreichend getestetem Funktionsumfang vorschlagen und die Freigabe abwarten; keine eigenmächtige Erhöhung. Buildnummern werden plattformspezifisch verwaltet; iOS-spezifische Änderungen im zentralen Changelog kennzeichnen.
- Nach jeder Projektkonfigurationsänderung unmittelbar `xcodebuild -list -project ios/Placessenger.xcodeproj` und danach die betroffene Build-Konfiguration prüfen; Fehler gemäß `AGENTS.md` behandeln.
- Produktgrundsätze, ADR-029 und die Statusgrenzen in `docs/ARCHITECTURE_BASELINE.md` beachten. Mockfunktionen nicht als produktiv darstellen.
