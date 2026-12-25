# ADR-040 – Beziehungen, Öffentlichkeit und beidseitige Blockierung

- **Status:** Accepted
- **Datum:** 24./25. Dezember 2026
- **Entscheidung:** Projektinhaber
- **Herkunft:** Ausdrücklicher Beschluss der Dokumentationsübergabe vom 24./25. Dezember 2026.

## Kontext

Placessenger benötigt soziale Beziehungen, behält aber öffentliche Pees und dezentrale Inhaltsreplikation bei.

## Entscheidung

1. Einseitiges Folgen ist ohne Zustimmung erlaubt.
2. Gegenseitiges Folgen ersetzt keine ausdrücklich bestätigte Verbindung. Eine bestätigte Verbindung kann als „Vernetzt“ dargestellt werden.
3. Beziehungslisten und Verbindungsdarstellungen sind standardmäßig öffentlich. Eine spätere Sichtbarkeitseinschränkung muss vom Nutzer gewählt werden können.
4. Alle Pees sind grundsätzlich öffentlich. Status als Folge oder bestätigte Verbindung gewährt keine private Inhaltsfreigabe.
5. Hinweise auf örtlich relevante Pees stammen standardmäßig von allen gefolgten Personen. Das sind Pee-Hinweise, keine Meldungen über aktuelle Aufenthaltsorte.
6. Blockieren wirkt beidseitig für Profile, Pees, Kartenmarkierungen und neue soziale Interaktionen in regelkonformen Clients.
7. Eine Blockierung löscht keine bestehende lokale Pee-Kopie. Das betroffene Gerät blendet sie aus; berechtigte Dritte dürfen sie weiterhin von diesem Gerät replizieren.
8. Blockierung ist kein globaler Widerruf und kein Löschgrund.
9. Bestehende Blockierungen gelten bei Sammelabrufen und Aktivitätshinweisen.

## Konsequenzen

Autorenblockierung, Inhaltsgültigkeit und die Rolle eines Quellgeräts sind getrennt zu modellieren. Screenshots und manipulierte oder extern kopierte Inhalte bleiben außerhalb einer absoluten Systemkontrolle.

## Offene Punkte

- Granularität von Beziehungssichtbarkeit und Verbindungsdarstellung.
- Verhalten bestehender Follow-Verbindungen beim Blockieren und Entblockieren.
- Synchronisationszeit und lokale Statusversion.
- Moderation und Meldung missbräuchlicher Inhalte.

## Verwandte ADRs

ADR-007, ADR-013, ADR-015, ADR-017, ADR-029.
