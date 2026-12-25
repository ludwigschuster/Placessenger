# ADR-042 – Unterhaltungen, Antwort-Pees, Reaktionen und Aktivität

- **Status:** Accepted
- **Datum:** 24./25. Dezember 2026
- **Entscheidung:** Projektinhaber
- **Herkunft:** Ausdrücklicher Beschluss der Dokumentationsübergabe vom 24./25. Dezember 2026.

## Kontext

Placessenger benötigt zusammengehörige, aber eigenständige Inhalte sowie eine begrenzte Reaktionsfunktion.

## Entscheidung

### Antwort-Pees

1. Eine Antwort ist ein neuer eigenständiger Pee mit eigener Identität, Autor, tatsächlicher Erstellungsposition und eigener Gültigkeitsverwaltung.
2. Antworten dürfen auf einen anderen Pee verweisen. Das Original begründet keine Lebensdauer- oder Eigentumsabhängigkeit.
3. Widerruf oder Ablauf eines referenzierten Pee macht die eigenständigen Antwort-Pees nicht ungültig.
4. Eine Unterhaltung behält einen gemeinsamen festen Gesprächsort. Jede Antwort muss innerhalb von 50 Metern um diesen Ort veröffentlicht werden.
5. Die Antwort behält ihre eigene tatsächliche Erstellungsposition.
6. Der gemeinsame Ortsanker darf nicht vom Bestand des ersten Pee abhängen.
7. Karte und Unterhaltung dürfen gemeinsame Orte durch Gruppierung hervorheben, aber eine konkrete Clustering- oder Heatmap-Logik ist noch offen.

### Sammelabruf und Stichtag

8. Ein bewusster Abruf im 50-m-Bereich umfasst alle zu diesem Zeitpunkt existierenden gültigen und zugänglichen Pees, Verzweigungen und bereits vorhandenen Reaktionen der Unterhaltung.
9. Der Berechtigungsstand ist zum Zeitpunkt des bewussten Abrufauftrags festgelegt. Spätere Veröffentlichungen werden nicht eingeschlossen.
10. Ein verzögerter Download erweitert den Stand nicht.
11. Ein erneuter bewusster Abruf am Ort erweitert den Stand um inzwischen hinzugekommene zugängliche Inhalte.

### Aktivitätshinweise

12. Nach einem Besuch darf die App erkennen lassen, dass neue zugängliche Pees oder Reaktionen hinzugekommen sind.
13. Der Hinweis löst keinen Download aus und enthüllt keine Inhalte.
14. Bestehende Blockierungen sind einzubeziehen.
15. Ein erneuter bewusster Abruf vor Ort ist nötig, um den neuen Stand freizugeben.

### Reaktionen

16. Reaktionen sind keine eigenständigen Pees und erzeugen keine Kartenmarkierung.
17. Ihre Gültigkeit endet höchstens mit dem zugehörigen Pee.
18. Widerruf oder Ablauf des zugehörigen Pee macht abhängige Reaktionen ungültig.
19. Reaktionen sind nur innerhalb von 50 Metern um den gemeinsamen Gesprächsort möglich.
20. Der Sammelabruf umfasst nur zum Stichtag bereits vorhandene Reaktionen.
21. Spätere Reaktionen erzeugen nur einen Aktivitätshinweis aus der Entfernung.
22. Der Reaktionsautor kann seine eigene Reaktion zurücknehmen.
23. Reaktionsinhalte bleiben dezentral gespeichert und werden nicht auf dem Backend gespeichert.

## Offene Punkte

- Unterhaltungskennung, Ortsanker und Metadatenminimierung.
- Zustand des Verweises nach Wegfall des Originals.
- Verbindliche serverseitige Semantik des Abrufstichtags.
- Reaktionsauswahl, Anzahl und Änderung.
- Umfang des Aktivitätshinweises und mögliche Anzahl.

## Verwandte ADRs

ADR-032, ADR-039, ADR-040, ADR-041.
