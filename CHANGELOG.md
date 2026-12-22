# Changelog

Dieses Changelog dokumentiert anhand der Git-Historie und Projektdokumentation nachvollziehbare Entwicklungsmeilensteine. Es weist ihnen keine nachträglich erfundenen Versionen, Veröffentlichungsdaten oder Buildnummern zu. Die Einordnung des ersten funktionierenden lokalen Prototyps als `0.1.0` ist angestrebt; die Xcode-Version wurde dafür noch nicht umgestellt. Das frühere UI-Mockup verwendete laut Projektinhaber bereits die Version `1.0`; eine öffentliche Produktivveröffentlichung ist daraus nicht abzuleiten.

Plattformübergreifende, iOS- und Android-spezifische Änderungen werden hier mit ihrem jeweiligen Geltungsbereich dokumentiert.

## Bisherige Entwicklungsmeilensteine

- **Backend-Foundation in Entwicklung:** Technische Go-Foundation, PostgreSQL-/PostGIS-Initialisierung, Health-/Readiness-API und Compose-Konfiguration gemäß ADR-035; Container- und Datenbankbetrieb stehen noch zur Validierung aus. Keine fachlichen Backend-Dienste.
- **Backend- und Infrastrukturstrategie beschlossen:** ADR-035 legt die technologische Grundlage für ein späteres Metadaten-Backend fest.
- **Erster manueller iPhone-Praxistest, 22. Dezember 2026:** Der Projektinhaber bestätigte die Live-Karte, die Erstellung und korrekte Anzeige eines lokalen Pee sowie dessen Erhalt nach vollständigem Beenden und erneutem Starten der App. Der grundlegende lokale Ablauf ist damit erstmals auf einem realen Gerät praktisch bestätigt; weitere Geräte- und Backup-Prüfungen bleiben offen.
- **Lokaler funktionaler iOS-Testprototyp** (`facc728`): Text-Pees mit tatsächlichem Standortfix erstellen, lokal speichern und wiederherstellen, auf Karte und in eigener Liste anzeigen sowie lokal widerrufen. Installationslokale Testidentität und Wiederaufnahme unbestätigter Speichervorgänge sind integriert. Keine globale Veröffentlichung oder produktive Gültigkeitsprüfung.
- **iOS-Live-Karte** (`d342dd9`): MapKit-Kartenorientierung und Anzeige lokal gespeicherter eigener Pees; bekannte Widerrufe werden ausgeblendet. Keine Backend-Discovery.
- **iOS-Welcome-Logo** (`fdd1750`, integriert über `20b5d9b`): zusammenhängendes Vektorasset für die korrigierte Darstellung des bestehenden Motivs.
- **Native iOS-Standorterfassung** (`bddf818`): gezielte Core-Location-Standortanfrage für die Pee-Erstellung nach ADR-033 mit Berechtigungs- und Fehlerbehandlung.
- **Lokale iOS-Persistenz** (`cdcd477`): SwiftData-Repository ohne CloudKit und Backup-Ausschluss gemäß ADR-034; der Backup-Ausschluss ist keine Verschlüsselung.
- **Pee Domain Model und Standortfix-Policy** (`fc96789`): fachliches Modell und Validierung gemäß ADR-032 und ADR-033; native Swift-Implementierung mit automatisierten Tests.
- **Monorepo und native Entwicklungsumgebung** (`2c7e7bd`): Migration der vorhandenen iOS-App und gemeinsame Repository-Struktur gemäß ADR-031.
- **iOS-UI-Prototyp und Projektgrundlagen** (`91c459e`, `03d57f6`): SwiftUI-Oberfläche mit Mockdaten sowie dokumentierte Produkt- und Architekturgrundlagen.

Aktuelle Testergebnisse und Einschränkungen, einschließlich der noch offenen iPhone-, Backup- und TestFlight-Prüfungen, stehen im [Projektstatus](docs/PROJECT_STATUS.md).
