# ADR-029 – Passive Replikation

- **ID:** ADR-029
- **Status:** Accepted, ausdrücklich verbindlich
- **Herkunft:** Sinngemäß aus bisheriger Planung rekonstruiert.

## Kontext
Unaufgeforderte Downloads widersprechen der bewussten Produktnutzung und verursachen unnötige Übertragung und Speicherung.

## Entscheidung
Fremde Pees werden nicht ungefragt vollständig im Hintergrund heruntergeladen oder repliziert. Replikation beginnt erst nach bewusster Benutzerinteraktion mit dem Pee. Ungelesene/nicht bewusst abgerufene Inhalte werden nicht automatisch repliziert. Metadaten können nach später festgelegten Regeln zur Discovery dienen.

## Begründung
Unterstützt Produktphilosophie, Datensparsamkeit und geringeren Speicher-/Netzwerk-/Energieverbrauch.

## Konsequenzen
Discovery-Metadaten und Inhalte sind getrennt zu behandeln. Eine zulässige Kopie entsteht nicht allein durch Nähe oder Hintergrundsync.

## Offene Fragen
Was genau als bewusste Interaktion gilt, Abbruchverhalten und Behandlung vorhandener Kopien.

## Verwandte ADRs
ADR-006 wird konkretisiert; ADR-013 wird eingeschränkt; ADR-014 bleibt diesem Grundsatz untergeordnet.
