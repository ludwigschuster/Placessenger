# ADR-041 – Autorenlebenszeichen, Gültigkeit und Offline-Prüfung

- **Status:** Accepted
- **Datum:** 24./25. Dezember 2026
- **Entscheidung:** Projektinhaber
- **Herkunft:** Ausdrücklicher Beschluss der Dokumentationsübergabe vom 24./25. Dezember 2026.

## Kontext

Die bisherige autorabhängige Gültigkeit wird um eine verständliche Inaktivitätsregel und eine getrennte lokale Offline-Prüffrist ergänzt.

## Entscheidung

1. Ein normaler Pee ist standardmäßig bis 180 Tage nach dem letzten bestätigten aktiven Online-Lebenszeichen seines Autors gültig.
2. Aktive Nutzung der App verlängert die Gültigkeit bestehender normaler Pees automatisch. Leseraktivität und Fremdreplikation verlängern sie nicht.
3. Jeder Pee kann die automatische Inaktivitätsbeendigung einzeln ausschalten. Diese Ausnahme ist jederzeit in beide Richtungen ändbar und ist keine Bearbeitung des veröffentlichten Inhalts.
4. Ein Pee mit Ausnahme bleibt ohne weitere Autoren-Lebenszeichen gültig, solange kein anderer gültiger Beendigungsgrund wie Widerruf besteht.
5. Die tatsächliche Gültigkeit, ein veralteter lokaler Prüfstatus und eine lokale Sichtbarkeitssperre sind getrennte Zustände.
6. Eine lokal gültige Kopie darf bis zu sieben Tage nach ihrer letzten erfolgreichen Gültigkeitsprüfung offline gelesen werden. Lokales Lesen oder erfolgloser Netzwerkzugriff setzen die Prüffrist nicht zurück.
7. Nach Ablauf der Prüffrist bleibt die Kopie gespeichert, wird jedoch bis zu einer erfolgreichen erneuten Prüfung ausgeblendet.
8. Die Sieben-Tage-Frist gilt auch für Pees ohne automatischen Inaktivitätsablauf.
9. Bei verfügbarer Verbindung gleicht die aktive App Statusänderungen ab und beteiligt sich im Rahmen der Geräte- und Betriebssystemmöglichkeiten am P2P-Netz.

Die automatische Beendigung nach 180 Tagen Inaktivität muss in der Nutzerführung deutlich und verständlich erklärt werden. Autoren sollen erkennen, dass aktive Online-Nutzung ihre Spuren verlängert und dass sie für jeden Pee eine Ausnahme wählen können.

Modus und Lebensdauer sollen nachvollziehbar bei der Erstellung und in der Verwaltung eigener Pees dargestellt werden. Der genaue UX-Wortlaut und die Platzierung bleiben offen. Eine Ablauf-Erinnerung ist als optionales UX-Konzept denkbar, aber Zeitpunkt und Zustellform sind nicht beschlossen.

## Konsequenzen

Ein veralteter Prüfstatus ist kein tatsächlicher Ablauf und kein Löschgrund. Eine offline gelesene Kopie kann weiterhin gespeichert bleiben.

Der Inhaltstext und Ursprungsort bleiben unverändert; der Gültigkeitsmodus ist ein separates verwaltbares Metadatum.

## Offene Punkte

- Technische Lebenszeichensignale und Nachweise.
- Zustandsübergänge bei Ablauf und späterer Autor-Rückkehr.
- Rückkehr vom Ausnahme- zum Standardmodus und Berechnung der neuen Frist.
- Weitergabe aus einem Gerät mit veraltetem lokalem Prüfstatus.
- Verhalten nicht erreichbarer Gültigkeitsdienste und kontrollierbarer Testuhren.

## Verwandte ADRs

ADR-015, ADR-016, ADR-017, ADR-032, ADR-034.
