# ADR-033 – Standortfix-Qualität bei Pee-Erstellung

- **Status:** Accepted, vorläufig und technisch zu validieren
- **Datum:** 22. Dezember 2026
- **Entscheidung:** Projektinhaber
- **Herkunft:** Ergänzende ausdrückliche Entscheidung zum Pee Domain Model.

## Kontext

ADR-032 ließ zulässiges Alter und horizontale Genauigkeit eines Standortfixes zunächst offen. Für den ersten funktionalen Prototyp werden nun vorläufige Grenzwerte und das Verhalten bei fehlendem Standort festgelegt. Sie betreffen ausschließlich den Standortfix bei der Erstellung und Veröffentlichung eines Pee.

## Entscheidung

- Beim Veröffentlichungszeitpunkt darf die horizontale Unsicherheit höchstens **25 Meter** betragen.
- Der Standortfix darf beim Veröffentlichungszeitpunkt höchstens **10 Sekunden alt** sein. Das Alter wird gegen den Veröffentlichungszeitpunkt geprüft, nicht gegen das Öffnen des Editors.
- **5 Meter** sind eine angestrebte Genauigkeit, sofern verfügbar, aber keine harte Annahmegrenze. Ein Fix zwischen 5 und 25 Metern kann verwendet werden, wenn er aktuell genug ist.
- Ab dem Veröffentlichungsversuch wird höchstens **20 Sekunden** auf einen geeigneten Fix gewartet. Fehlt ein geeigneter Fix oder ist er zu alt/ungenau, ist eine neue Standortmessung anzufordern. Bleibt ein geeigneter Fix bis zum Ablauf der Wartezeit aus, darf der Pee nicht veröffentlicht werden.
- Bei verweigerter Standortberechtigung, reduzierter Genauigkeit, ungültigen Messwerten oder fehlgeschlagener Messung darf kein Ersatzstandort verwendet werden. Es gibt keine Demo-Koordinaten und keine manuell ausgewählte Position als Fallback.
- Bei einem fehlgeschlagenen Veröffentlichungsversuch bleiben die eingegebenen Inhalte erhalten. Die Oberfläche soll verständlich über das Problem informieren und einen erneuten Versuch ermöglichen.
- Die Grenzwerte werden zentral und unabhängig von SwiftUI sowie Core Location beschrieben. Sie sind vorläufig und anhand praktischer Tests auf realen Geräten zu validieren.

## Abgrenzung

Standortgenauigkeit und Fix-Alter bestimmen nur, ob der Ursprungsstandort für eine Pee-Erstellung akzeptabel ist. Sie sind weder **Discovery-Radius** noch **Pee-Gültigkeitsdauer** oder **KeepAlive-Frist**. Diese Werte werden durch ADR-033 nicht festgelegt oder verändert.

Der Domain Layer prüft Koordinaten, horizontale Genauigkeit und Messzeitpunkt relativ zum Veröffentlichungszeitpunkt. Berechtigungen, reduzierte Core-Location-Genauigkeit, Messwiederholung, 20-Sekunden-Warteablauf und UI-Rückmeldung gehören zur späteren Location-Integration. Diese ADR genehmigt keine Core-Location-Integration, Persistenztechnologie oder Backup-Regel.

## Konsequenzen

- Die Swift-Domain-Policy enthält zentral die vorläufigen Werte 5 m, 25 m, 10 Sekunden und 20 Sekunden. `Pee.publish` lehnt Fixes ab, die älter als 10 Sekunden oder ungenauer als 25 Meter sind.
- Ein Zeitstempel allein beweist nicht, dass eine Messung tatsächlich vom Gerät stammt. Die spätere Location-Integration muss Berechtigung und Messfehler korrekt behandeln und darf Demo-Daten nicht als echte Messung ausgeben.
- Vor produktiver Nutzung sind Grenzwerte, tatsächliches Gerätverhalten, Fehlertexte und Wiederholungsablauf praktisch zu validieren.

## Verwandte ADRs

ADR-003 – Ortsgebundene Kommunikation; ADR-032 – Pee Domain Model.
