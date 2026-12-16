# ADR-005 – Zentrales Metadatenverzeichnis

- **ID:** ADR-005
- **Status:** Accepted
- **Herkunft:** Sinngemäß aus bisheriger Planung rekonstruiert.

## Kontext
Entdeckung soll möglich sein, ohne Inhalte zentral zu speichern.

## Entscheidung
Ein zentrales Backend darf ausschließlich Metadaten und Verwaltungsinformationen verwalten. Ursprünglich erwogen: Standort, Zeitstempel und Benutzername/Autorenreferenz.

## Begründung
Ein Verzeichnis ermöglicht Auffinden von Pees, ohne ein zentrales Inhaltsarchiv zu bilden.

## Konsequenzen
Metadaten können personenbezogen und sensibel sein. Minimierung, Zweckbindung, Retention und Zugriffsregeln sind erforderlich. Diese Entscheidung legt kein Schema fest.

## Offene Fragen
Erlaubte Metadaten, Identifikatoren, Schema, Aufbewahrung, Zugriff und Datenschutzfolgen.

## Verwandte ADRs
ADR-003, ADR-012; zusätzliche Peer-Directory-Grundlage in `../ARCHITECTURE_BASELINE.md`.
