# ADR-038 – Aggregierte Statistik der Profilgestaltung

- **Status:** Accepted
- **Datum:** 24./25. Dezember 2026
- **Entscheidung:** Projektinhaber
- **Herkunft:** Ausdrücklicher Beschluss der Dokumentationsübergabe vom 24./25. Dezember 2026.

## Kontext

Die Profilgestaltung soll weiterentwickelt werden. Dafür wird die Verbreitung eingestellter Gestaltungselemente benötigt, nicht individuelles Nutzungsverhalten.

## Entscheidung

1. Das Backend erfasst täglich aggregierte Bestandszahlen je Gestaltung beziehungsweise Gestaltungselement aus den für die Profilanzeige ohnehin benötigten Gestaltungsdaten.
2. Die zeitliche Entwicklung dieser täglichen Gesamtzahlen darf erfasst werden.
3. Erfasste Daten dürfen keine individuellen Aktivitätstage, Besuchsverläufe oder persönlichen Besuchszähler beschreiben.
4. Diese Statistik ist serverseitig; eine zusätzliche lokale Nutzungserfassung oder alternative lokale Aktivitätsmessung ist kein Teil dieses Beschlusses.
5. Erklärender Vorschlag: „Wir zählen, wie häufig Pfoten, Farben und Profilrahmen eingestellt sind. Damit entwickeln wir beliebte Gestaltungen weiter. Für diese Statistik speichern wir keine individuellen Aktivitätsverläufe.“

## Konsequenzen

Aggregierte Zahlen sind keine automatische Anonymisierung personenbezogener Ausgangsdaten. „Serverseitig“ oder „ohnehin vorhanden“ ist keine Einwilligungsbefreiung.

Rechtsgrundlage, Zweck, Datenminimierung, Transparenz, Protokollierung und gegebenenfalls Einwilligung sind vor Implementierung konkret zu prüfen, einschließlich § 25 TDDDG und DSGVO.

## Offene Punkte

- Konkretes serverseitiges Aggregationsverfahren, Tagesabgrenzung beziehungsweise Uhrzeit, Aufbewahrungsdauer und Zugriffsschutz.
- Pflicht oder Möglichkeit eines klaren Nutzerhinweises oder einer Einwilligung.
- Technische Rückmeldung und Aktualisierungshäufigkeit der Darstellung.

## Verwandte ADRs

ADR-035, ADR-036, ADR-037.
