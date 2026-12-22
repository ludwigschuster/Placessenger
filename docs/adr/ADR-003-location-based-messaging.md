# ADR-003 – Ortsgebundene Kommunikation

- **ID:** ADR-003
- **Status:** Accepted
- **Herkunft:** Sinngemäß aus bisheriger Planung rekonstruiert.

## Kontext
Placessenger soll reale Orte und Entdeckung statt ortsunabhängigen Medienkonsum in den Mittelpunkt stellen.

## Entscheidung
Pees sind mit realen geografischen Orten verbunden; Ort ist wesentlicher Teil des Erlebnisses.

## Begründung
Ortsbezug fördert reale Entdeckung und Begegnung.

## Konsequenzen
Standortdaten sind sensibel und müssen minimiert und transparent behandelt werden. Heute verwendet der Prototyp feste Demo-Koordinaten, keine echte Ortung.

## Offene Fragen
Discovery-Standortgenauigkeit, Sichtbarkeit, Entfernung, Zugriffsradius, Berechtigungen und Retention. Die vorläufigen Qualitätsgrenzen eines Standortfixes bei der Erstellung sind in ADR-033 festgelegt; sie bestimmen weder Discovery-Genauigkeit noch Radius.

## Verwandte ADRs
ADR-005, ADR-008; `../OPEN_DECISIONS.md`.
