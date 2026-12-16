# ADR-009 – Ende-zu-Ende-Verschlüsselung

- **ID:** ADR-009
- **Status:** Proposed
- **Herkunft:** Sinngemäß aus bisheriger Planung rekonstruiert; ausdrücklich Vorschlag, kein akzeptierter technischer Beschluss.

## Kontext
Dezentrale Speicherung allein garantiert keine Vertraulichkeit von Inhalten oder Übertragung.

## Vorschlag
Geeignete kryptografische Verfahren und Ende-zu-Ende-Verschlüsselung für Inhalte/Übertragung untersuchen.

## Begründung
Vertraulichkeit soll auch gegenüber vermittelnder Infrastruktur geschützt werden.

## Konsequenzen
Hohe Anforderungen an Identität, Schlüsselverwaltung, Austausch, Empfänger- und Berechtigungsmodell, Wiederherstellung sowie Gerätewechsel. Keine konkrete Kryptografie wird hier beschlossen.

## Offene Fragen
Kryptografische Identität, Algorithmen/Protokolle, Schlüssel, Persistenz, Wiederherstellung und Widerruf.

## Verwandte ADRs
ADR-004, ADR-010, ADR-014; `../SECURITY.md`.
