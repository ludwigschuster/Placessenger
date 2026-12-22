# ADR-035 – Backend-Technologie und Infrastrukturstrategie

- **Status:** Accepted
- **Datum:** 22. Dezember 2026
- **Entscheidung:** Projektinhaber
- **Bezug:** ADR-012 – Backend-Technologie
- **Herkunft:** Ausdrücklicher Beschluss des Projektinhabers.

## Kontext

Placessenger verfügt über einen funktionierenden nativen iOS-Prototyp mit lokalem Domain Model, Standorterfassung, Persistenz und Kartenansicht.

Der nächste Entwicklungsschritt ist der Aufbau einer zentralen Backend-Infrastruktur zur späteren Verwaltung von Metadaten, Geräte- und Autorenidentitäten, Peer-Verzeichnissen, Gültigkeitsinformationen und Widerrufen.

Das Backend darf gemäß den bestehenden Architekturentscheidungen keine persistenten Kopien von Pee-Inhalten speichern. Die weitergehende bestehende Grenze aus ADR-004 – Dezentrale Inhaltspeicherung gilt unverändert: keine zentrale Inhaltsdatenbank, auch nicht temporär oder verschlüsselt.

Die Infrastruktur soll zunächst mit geringem administrativem und finanziellem Aufwand betrieben werden können und langfristig bedarfsgerecht skalierbar sein.

## Entscheidung

1. Go wird als Programmiersprache für das Backend verwendet.
2. PostgreSQL wird als relationale Datenbanktechnologie eingesetzt.
3. PostGIS wird zur Verarbeitung geografischer Informationen und geografischer Abfragen verwendet.
4. Das Backend wird zunächst als modularer Monolith implementiert.
5. Die externe Anwendungsschnittstelle basiert auf REST und JSON.
6. OpenAPI dient zur plattformunabhängigen Dokumentation und Spezifikation der API.
7. Backend und Datenbank werden als getrennte Container betrieben und über Docker Compose orchestriert.
8. Die lokale Entwicklungsumgebung wird auf der Synology-Infrastruktur des Projektinhabers im privaten Netzwerk betrieben.
9. Für externe Tests ist ein netcup VPS vorgesehen.
10. Die Infrastruktur wird entsprechend tatsächlicher Last und technischer Anforderungen weiterentwickelt. Eine vorzeitige Einführung von Kubernetes oder einer Microservice-Architektur wird vermieden.

## Architekturprinzipien

- Keine persistente zentrale Speicherung von Pee-Inhalten, auch nicht verschlüsselt.
- Trennung von API, fachlicher Logik und Datenbankzugriff.
- Fachlich getrennte Module innerhalb einer gemeinsamen Backend-Anwendung.
- Plattformunabhängiger API-Vertrag für iOS und Android.
- Konfiguration unabhängig vom Anwendungsquellcode.
- Keine Zugangsdaten oder Geheimnisse im Git-Repository.
- Persistente Datenbank-Volumes unabhängig vom Lebenszyklus der Container.
- Keine unmittelbare öffentliche Erreichbarkeit der Datenbank.
- Keine öffentliche Bereitstellung privater Entwicklungsinfrastruktur.
- Keine unnötige Bindung an proprietäre Hosting- oder Cloud-Dienste.

## Konsequenzen

Die Backend-Anwendung kann zunächst auf einem einzelnen Host betrieben werden.

Durch Containerisierung kann die Anwendung später in eine andere geeignete Hosting-Umgebung migriert werden. Persistente Daten müssen dabei gesondert behandelt werden.

Der modulare Aufbau ermöglicht eine spätere gezielte Trennung und Skalierung einzelner Komponenten bei nachgewiesenem Bedarf.

Die fachliche API wird unabhängig von den nativen Implementierungen für iOS und Android spezifiziert.

Metadaten bleiben sensible Daten. Die Wahl der Backend-Technologien stellt keine Freigabe zur Sammlung zusätzlicher personenbezogener Informationen dar.

## Weiterhin offene Entscheidungen

- Account-, Autoren- und Geräteidentität
- Authentifizierungs- und Autorisierungsverfahren
- Kryptografische Architektur und Schlüsselverwaltung
- Verbindliches Metadatenschema
- Datenaufbewahrung und Backend-Backup-Verhalten
- Discovery-Radius und Sichtbarkeit
- Konkrete Gültigkeits- und KeepAlive-Fristen
- P2P-Transport und gegebenenfalls Relay
- HTTPS-Reverse-Proxy und öffentliche Netzwerkarchitektur
- Produktives Hosting und Skalierungsplattform
- Betriebsüberwachung und Verfügbarkeitsanforderungen

Diese Entscheidungen werden separat getroffen und nicht im Rahmen dieses ADR vorweggenommen.

## Verhältnis zu bestehenden Entscheidungen

ADR-035 konkretisiert die zuvor offene ADR-012 – Backend-Technologie. ADR-004 – Dezentrale Inhaltspeicherung, ADR-005 – Zentrales Metadatenverzeichnis, ADR-016 – Zentrale Gültigkeitsverwaltung und ADR-029 – Passive Replikation bleiben unverändert gültig. Die Entscheidung allein implementiert weder Backend noch Infrastruktur.
