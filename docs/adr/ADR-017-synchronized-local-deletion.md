# ADR-017 – Synchronisierte Löschung lokaler Kopien

- **ID:** ADR-017
- **Status:** Accepted
- **Herkunft:** Sinngemäß aus bisheriger Planung rekonstruiert.

## Kontext
Widerruf und Ablauf sollen auch bereits replizierte Inhalte betreffen.

## Entscheidung
Regelkonforme Geräte sollen synchronisiert erkennen, wenn ein Pee ungültig/widerrufen ist, und die Kopie löschen oder unverzüglich unzugänglich machen.

## Begründung
Verteilter Speicher soll Widerruf nicht wirkungslos machen.

## Konsequenzen
Offline-Geräte können verzögert reagieren. Gültigkeitsmodell muss Offline-Zeit und Fristen begrenzen; absolute Löschgarantie ist ausgeschlossen.

## Offene Fragen
Synchronisierung, Tombstones (Vorschlag), Ablauf, Offline-Fristen und Nachweise.

## Verwandte ADRs
ADR-004, ADR-015, ADR-016, ADR-029.
