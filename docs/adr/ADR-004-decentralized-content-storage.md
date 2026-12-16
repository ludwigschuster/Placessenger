# ADR-004 – Dezentrale Inhaltspeicherung

- **ID:** ADR-004
- **Status:** Accepted
- **Herkunft:** Sinngemäß aus bisheriger Planung rekonstruiert.

## Kontext
Zentrale Speicherung persönlicher Nachrichten würde Datenhoheit und Datenminimierung untergraben.

## Entscheidung
Nachrichteninhalte werden ausschließlich auf Endgeräten der Teilnehmer gespeichert. Ein zentrales Backend ist keine dauerhafte oder temporäre Inhaltsdatenbank.

## Begründung
Dezentrale Datenhaltung, stärkere Datenhoheit und geringere zentrale Sammlung sensibler Inhalte.

## Konsequenzen
Verfügbarkeit, Synchronisierung und Löschung müssen ohne zentrale Inhaltsdatenbank gelöst werden. Geräte- und Cloud-Backups sind relevante Risiken, nicht automatisch mit dieser Entscheidung vereinbar.

## Offene Fragen
Lokale Persistenz, Verschlüsselung, Backup-Ausschlüsse, Retention und Gerätewechsel.

## Verwandte ADRs
ADR-005, ADR-013, ADR-017, ADR-029.
