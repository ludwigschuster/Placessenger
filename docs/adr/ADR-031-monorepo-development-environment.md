# ADR-031 – Monorepo und native Entwicklungsumgebung

- **Status:** Accepted
- **Datum:** 22. Dezember 2026
- **Entscheidung:** Projektinhaber
- **Herkunft:** Ausdrücklicher Auftrag zur Monorepo-Migration und deren Freigabe.

**Nachtrag:** Aussagen zu offenen Backend- und Infrastrukturtechnologien geben den damaligen Stand wieder; ADR-035 – Backend-Technologie und Infrastrukturstrategie konkretisiert diesen später teilweise.

## Kontext

Placessenger umfasst eigenständige native mobile Anwendungen sowie zukünftiges Backend und Infrastruktur. Gemeinsame Produkt- und Architekturdokumentation soll zusammen mit dem bestehenden iOS-Prototyp gepflegt werden. Git-Historie und Repository-URL bleiben erhalten.

## Entscheidung

- Placessenger wird als Monorepo mit den Bereichen `ios/`, `android/`, `backend/`, `infra/`, `docs/` und `scripts/` geführt.
- Visual Studio Code mit GitHub Copilot ist die zentrale Agentenumgebung; agentengestützte Implementierung erfolgt primär dort.
- iOS und Android bleiben eigenständige native Implementierungen: Swift/SwiftUI mit Xcode beziehungsweise Kotlin mit Android Studio. Native IDEs bleiben insbesondere für Vorschau, Simulatoren, Debugging, Analyse und Deployment relevant.
- Gemeinsame Produkt-, Architektur- und Schnittstellendokumentation liegt im Repository. Backend- und Infrastrukturtechnologien bleiben offen.

## Begründung und Konsequenzen

Eine gemeinsame Versionshistorie erleichtert koordinierte Änderungen, während native Projektstrukturen und Toolchains eigenständig bleiben. Die vorhandene iOS-Anwendung wird nach `ios/` verschoben; Android, Backend und Infrastruktur sind zunächst nur strukturell vorgesehen. Gemeinsamer Core, Android-UI-Framework und konkrete Build-Technologie bleiben offen.

Die iOS-Entwicklung mit VS Code, Copilot, Xcode-Toolchain und Simulator-Build wurde am 22. Dezember 2026 technisch validiert. Ein Build belegt keine fachliche Korrektheit oder TestFlight-Distribution.

## Verhältnis zu bestehenden Entscheidungen

ADR-002 legt iOS und Android als Zielplattformen fest. ADR-011 dokumentiert den zuvor offenen Stand; die spätere Entscheidung für die native Kotlin-Richtung wird hier ausdrücklich ergänzt, nicht rückwirkend in die historische Entscheidung hineingelesen. Die bestehenden fachlichen Architektur-Baselines und ihre bekannten Widersprüche werden hier nicht aufgelöst.

## Offene Fragen

Android-UI-Framework und Mindestversion, gemeinsame Core- und Schnittstellenstrategie, Backend- und Infrastrukturtechnologien sowie zukünftige Testverfahren bleiben offen.
