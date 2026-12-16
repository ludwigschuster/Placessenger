# ADR-016 – Zentrale Gültigkeitsverwaltung

- **ID:** ADR-016
- **Status:** Accepted
- **Herkunft:** Sinngemäß aus bisheriger Planung rekonstruiert.

## Kontext
Dezentrale Kopien sollen mit überprüfbarem Lebenszyklus und Widerruf vereinbar sein.

## Entscheidung
Gültigkeit/Alive-Status soll zentral verwaltet oder prüfbar sein; Backend speichert dafür Verwaltungsinformationen, keine Nachrichteninhalte. `isAlive` ist ein konzeptioneller Begriff, kein beschlossenes Schema.

## Begründung
Ermöglicht regelkonforme Gültigkeitskontrolle auch bei Replikation.

## Konsequenzen
Online-/Offline-Verhalten und befristete Nachweise müssen gemeinsam entworfen werden.

## Offene Fragen
Datenmodell, Autorisierung, Fristen, Nachweise, Verfügbarkeit und Offline-Validierung.

## Verwandte ADRs
ADR-005, ADR-015, ADR-017; Author KeepAlive und Zertifikate in `../ARCHITECTURE_BASELINE.md`.
