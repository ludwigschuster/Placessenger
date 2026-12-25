# ADR-039 – Räumliche Discovery und ausstehende Abrufe

- **Status:** Accepted
- **Datum:** 24./25. Dezember 2026
- **Entscheidung:** Projektinhaber
- **Herkunft:** Ausdrücklicher Beschluss der Dokumentationsübergabe vom 24./25. Dezember 2026.

## Kontext

Pees sollen außerhalb des unmittelbaren Orts in einer größeren Discovery-Umgebung auffindbar sein, während der eigentliche Inhalt erst nach bewusstem Abruf geladen werden darf.

## Entscheidung

1. Discovery-Metadaten dürfen eine größere, noch festzulegende Umgebung abdecken.
2. Ein eigenständiger Pee darf beim ersten bewussten Abruf innerhalb von 50 Metern um seinen Ursprung abgerufen werden.
3. Für eine Unterhaltung gilt der gemeinsame 50-m-Gesprächsort aus ADR-042.
4. Ein bewusster Öffnungs- oder Abrufversuch erzeugt einen ausstehenden Downloadauftrag, wenn eine zulässige Quelle oder Datei nicht sofort verfügbar ist.
5. Der Auftrag bleibt nach Verlassen des Orts bestehen, bis der abrufberechtigte Inhalt gelingt oder der Pee beziehungsweise die Berechtigung nicht mehr gültig oder zugänglich ist.
6. Eine Berechtigung wird nicht allein durch spätere Erreichbarkeit erweitert. Der Nachladeauftrag und der bei ihm festgelegte Berechtigungsstand sind getrennte Zustände.
7. Bereits bewusst erhaltene, lokal vorhandene und gültige Kopien dürfen außerhalb des Ursprungsorts gelesen werden.

## Konsequenzen

Der Auftrag darf keine fortlaufende aggressive Abfrage erzwingen. Keine Quelle zu erreichen ist kein garantiertes Erfolgsszenario.

## Offene Punkte

- Größerer Discovery-Bereich und Metadatenprojektion.
- Retry-Abstände, Wiederaufnahme, Abbruch und Speicherlimits.
- Genauigkeit und Manipulationsschutz der Ortsprüfung.
- Hintergrundmöglichkeiten und Statusanzeige.
- P2P-Transport und erreichbare Quellen.

## Verwandte ADRs

ADR-006, ADR-029, ADR-032, ADR-033, ADR-041, ADR-042.
