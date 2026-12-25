# Roadmap

Ich entwickle Placessenger mit Unterstützung von KI. Hier halte ich fest, was schon klappt, woran ich gerade arbeite und was ich danach ausprobieren möchte. Die ausführlichen Beschlüsse und Prüfschritte stehen weiter unten.

<!-- placessenger-roadmap:overview:start -->
![Placessenger: was schon klappt, woran ich arbeite und was danach kommt.](assets/placessenger-roadmap.svg)

| Schritt | Stand | Woran ich es erkenne |
|---|---|---|
| Die ersten Pees sind da | Klappt schon | Ich kann lokale Pees erstellen, wiederfinden und widerrufen. Auf meinem iPhone bleiben erstellte Pees nach einem Neustart erhalten. |
| M1 – Die Regeln einbauen | Noch prüfen | 67 Swift-Tests, iOS-Build sowie Go-Tests und -Build bestehen. PostGIS ist noch nicht geprüft. |
| M2 – App und Server verbinden | Geplant | Die App kann sich anmelden und die nötigen Metadaten mit dem Server austauschen. Zugriffe werden geprüft; die Pee-Inhalte bleiben auf den Handys. |
| M3 – Pees von Handy zu Handy | Geplant | Ein dritter Nutzer kann einen vor Ort angeforderten Pee von einem Leser bekommen, wenn das Handy des Autors offline ist. Verzögerte Downloads holen nur den damals angeforderten Stand nach. |
| M4 – Am selben Ort antworten | Geplant | Ich kann am selben Ort antworten, eine Unterhaltung abrufen und mit Pfoten oder Emojis reagieren. Neue Beiträge werden erst beim nächsten bewussten Abruf vor Ort lesbar. |
| M5 – Mit Bekannten ausprobieren | Geplant | Die nötigen Geräte- und Sicherheitsprüfungen sind erledigt. Bekannte können die App mit Antworten, Reaktionen und Sammelabrufen über TestFlight ausprobieren. |

Stand: 25. Dezember 2026. „Noch prüfen“ heißt: Es ist etwas gebaut, aber wichtige Prüfungen oder mein eigenes Ausprobieren stehen noch aus.
<!-- placessenger-roadmap:overview:end -->

Hier sammle ich, was für Placessenger bereits entstanden ist und was noch folgen könnte. Die Reihenfolge und Versionsnummern stehen nicht fest. Ob P2P, mobile Hintergrundkommunikation und die Zusammenarbeit zwischen den Plattformen wie geplant funktionieren, muss früh geprüft werden. Die beschlossenen technischen Grundlagen und offenen Entscheidungen gelten weiterhin.

0. **Grundlagen** – Repository, Dokumentation und Hinweise für KI-Agenten, UI-Prototyp, Xcode Cloud und TestFlight. Die Angaben zu den beiden letzten Abläufen stammen teilweise vom Entwickler und sind anhand des Repositorys nicht vollständig überprüft.
1. **Lokale Pees** – fachliche Modelle, dauerhafte Speicherung, Repository-Abstraktion, Pees erstellen, lesen und verwalten, lokaler Widerruf und automatisierte Tests. iOS-Persistenz und Backup-Ausschluss sind durch ADR-034 entschieden und implementiert; Oberfläche und Standortdienst sind in den lokalen Ablauf integriert.
2. **Standort** – echte Standortbestimmung und Berechtigungen, ortsbezogene Entdeckung, Distanzberechnung und geografische Zuordnung von Pees.
3. **Identität und Sicherheit** – Identitätsmodell, kryptografische Identität und Schlüsselverwaltung, Signaturen, Sicherheitsarchitektur und erneute Export-Compliance-Prüfung.
4. **Gerätewechsel** – spätere bewusste und autorisierte direkte Übertragung lokaler Pee-Daten. Bei Geräteverlust oder Deinstallation können bis dahin lokal gespeicherte Pees verloren gehen; das ist gemäß ADR-034 ausdrücklich akzeptiert. Verschlüsselung und konkrete Übertragungsautorisierung müssen vorher entschieden sein.
5. **Backend und Peer-Verzeichnis** – minimale Metadatenverwaltung, zentrales Peer-Verzeichnis, Discovery und Verwaltungsfunktionen.
6. **Verbindung zwischen Geräten** – Verbindungsaufbau, geschützte Kommunikation, bewusster Inhaltsabruf, dezentrale Bereitstellung und passive Replikation.
7. **Kontrolle über eigene Pees** – Author KeepAlive, Kill Switch, Gültigkeitsnachweise, synchronisierter Widerruf, Löschung ungültiger lokaler Kopien und Offline-Verhalten.
8. **Plattformen verbinden** – Android, Interoperabilität und kompatible Protokolle und Datenformate.
9. **Öffentliche Beta** – Sicherheits- und Datenschutztests, Moderation und Missbrauchsprävention, Stabilität, Performance, Energieverbrauch und Tests mit externen Personen.
10. **Öffentliche Veröffentlichung** – Store-Veröffentlichung, Betrieb, Wartung und Monitoring.

### Zielumfang der ersten vernetzten iOS-Version

Der bestätigte Zielumfang B ist kein verkleinertes P2P-Proof-of-Concept, sondern ein vollständiges Ortsgesprächserlebnis. Geplant sind Text-Pees, bewusste Abrufe, ausstehende Downloads, P2P-Weitergabe, eigenständige Antwort-Pees an einem festen Gesprächsort, Sammelabrufe mit festem Stichtag, Aktivitätshinweise, abhängige Reaktionen und konsistente Gültigkeits-/Widerrufsregeln. Monetarisierung, vollständige Social-Oberflächen und Profilstatistik bleiben spätere Ausbauschritte.

Die erste vernetzte Nutzung soll in einem geschlossenen externen Testerkreis aus bekannten Personen über externe TestFlight-Testrollen erfolgen. Keine öffentliche Beta oder automatische Freigabe zukünftiger Builds ist beschlossen.

P2P und die Plattformen können auch früher in kleinen Experimenten untersucht werden, ohne produktive Kommunikationsfunktionen vorwegzunehmen. ADR-029 verbietet ungefragte vollständige Hintergrundreplikation fremder Pees.

## Erreichter iOS-Meilenstein

Am 22. Dezember 2026 habe ich auf einem iPhone die Live-Karte ausprobiert und einen lokalen Pee erstellt. Er wurde korrekt angezeigt und war nach vollständigem Beenden und erneutem Start der App noch da. Damit ist der grundlegende lokale Ablauf erstmals praktisch bestätigt. Zuvor bestanden 56 automatisierte Tests auf dem macOS-Testhost; das ist eine andere Prüfung als der manuelle Test auf dem iPhone.

Noch offen sind unter anderem gezielte iPhone-Tests der Standortqualität und von Berechtigungsänderungen, Fehler- und Widerrufsszenarien sowie tatsächlichen Backup- und Restore-Vorgängen. Der Gerätetest belegt nicht, dass Xcode Cloud und TestFlight nach der Projektverschiebung funktionieren. Details stehen im [Projektstatus](PROJECT_STATUS.md).

## Priorisierter Umsetzungsplan

1. **Technische Fundamente** – Identität, Authentisierung, Gerätebindung, P2P-Transport, Backend-Metadaten und Gültigkeitsprüfung nach vorheriger ADR-Ausarbeitung.
2. **Domänenmodell und Persistenz** – Unterhaltungen, feste Ortsanker, Antwort-Pees, Reaktionen, Abrufstände, Lebenszeichen, Offline-Prüfung und ausstehende Downloads testen.
3. **Ortsbezogener Abruf** – Erstellungsfix, 50-m-Abrufprüfung, Discovery, bewusste Abrufaufträge und lokale Gültigkeitsanzeige.
4. **P2P und Replikation** – Drei-Geräte-Nachweis, Quelle von B für nicht erreichbares A, passive Replikation nur nach bewusstem Abruf.
5. **Unterhaltungen** – feste 50-m-Gesprächsort, eigenständige Antworten, festen Berechtigungsstichtag und verzögerten Sammelabruf.
6. **Aktivität und Reaktionen** – hinweisbare neue Aktivität ohne Vorschau oder Download, abhängige Reaktionen und eigenes Zurücknehmen.
7. **Gültigkeit und Sicherheit** – 180-Tage-Inaktivität, dauerhafte Ausnahme, sieben Tage Prüffrist, Widerruf, Blockierung und lokale Datenentfernung.
8. **Geschlossener externer Test** – bekannte Tester, Melde-/Blockierweg, Datenschutz, Export Compliance, externe TestFlight-Einreichung und reale Geräteprüfung.
9. **Spätere Ausbauschritte** – Folgen und bestätigte Verbindungen, Monetarisierung, Kosmetik, aggregierte Gestaltungsstatistik und Android.

## Zuordnung bestätigter Beschlüsse

| Beschluss | Bestehende Grundlage | ADR | Noch offene Ableitung | Geplanter Meilenstein |
|---|---|---|---|---|
| Freiwillige Abo-Unterstützung und gleichwertige Kosmetik | ADR-036 | ADR-037 | Store-Produkte, Kauffluss, Abo-Ende, Zahlungswiederherstellung | Monetarisierung nach iOS-Zielumfang B |
| Serverseitige tägliche Aggregatstatistik der Profilgestaltung | ADR-035, ADR-036 | ADR-038 | Tagesgrenze, Aufbewahrung, Zugriffsschutz und Rechtsgrundlage | Statistik nach Datenschutz- und Backend-Ausarbeitung |
| 50-m-Abruf, Sammelabruf und ausstehender Download | ADR-032, ADR-033 | ADR-039, ADR-042 | Transport, Berechtigungsnachweis, Retry, Cache | Ortsabruf und P2P |
| Folgen, bestätigte Verbindung, öffentliche Beziehungsdaten und Blockierung | ADR-007, ADR-029 | ADR-040 | Sichtbarkeitsgranularität, Entsperren, Moderation | Social-Ausbau |
| 180-Tage-Inaktivität, dauerhafte Ausnahme und sieben Tage Offline-Prüfung | ADR-015 bis ADR-017 | ADR-041 | Nachweise, Zustände, Rückkehr des Autors | Gültigkeits- und Offline-Meilenstein |
| Eigenständige Antworten, gemeinsamer Ort, Aktivität und Reaktionen | ADR-032, ADR-029 | ADR-042 | Unterhaltungskennung, Stichtag, Reaktionsdetails | Unterhaltungen und Reaktionen |
| Erste vernetzte iOS-Nutzung, Umfang B, geschlossener externen Test | ADR-031 bis ADR-036 | ADR-043 | P2P, Meldeweg, Testumgebung, App Review | Erste vernetzte iOS-Version |

## Konkrete Abnahmeszenarien

Die folgenden Szenarien sind Planungsnachweise und noch nicht ausgeführt:

1. **Erstellung außerhalb des Abrufbereichs:** Ein Autor erstellt einen Text-Pee mit gültigem Erstellungsfix. Der Pee ist nicht außerhalb eines 50-m-Abrufbereichs neu berechtigt.
2. **Ausstehender Download:** Ein berechtigter Abruf vor Ort bleibt ausstehend, wenn keine Quelle erreichbar ist, und wird nach Verlassen des Ortes fortgesetzt, sobald eine geeignete Quelle gefunden wird.
3. **Drei Geräte:** A veröffentlicht, B ruft bewusst ab und ist weiterhin Quelle, während A nicht erreichbar ist. C erhält die zulässige Kopie nur aus einem bewussten Abrufzusammenhang.
4. **Eigenständige Antworten:** Antworten behalten echte Erstellungspositionen und eigene Lebenszyklen; alle Antworten respektieren den gemeinsamen festen 50-m-Ort.
5. **Sammelabruf:** Ein Sammelabruf enthält den berechtigten Stichtag samt vorhandenen Verzweigungen und Reaktionen. Ein verzögert eintreffender Download enthält keine späteren Veröffentlichungen.
6. **Hinweis aus der Entfernung:** Nach einem Ortbesuch erscheint ohne Vorschau und Download ein Hinweis auf neue Aktivität. Der erneute bewusste Abruf am Ort erweitert den Stand.
7. **Widerruf und Antworten:** Widerruf des ersten Pee macht seinen Inhalt und abhängige Reaktionen ungültig; gültige Antwort-Pees und ihr gemeinsamer Ortsbezug bleiben bestehen.
8. **Reaktionen:** Der Autor kann seine eigene Reaktion zurücknehmen. Neue Reaktionen werden erst nach dem erneuten Abruf vor Ort sichtbar.
9. **Inaktivität:** Aktive Online-Lebenszeichen verlängern normale Pees; Leseraktivität allein nicht. Nach 180 Tagen ohne Bestätigung läuft ein normaler Pee ab.
10. **Dauerhafte Ausnahme:** Ein einzelner Pee ohne Inaktivitätsablauf bleibt auch bei langer Abwesenheit des Autors gültig und widerrufbar; die Auswahl kann später geändert werden.
11. **Offline-Prüfung:** Eine gültige Kopie wird innerhalb von sieben Tagen nach der letzten erfolgreichen Gültigkeitsprüfung offline gelesen. Danach bleibt sie gespeichert, wird aber bis zur erneuten Prüfung ausgeblendet.
12. **Automatischer Statusabgleich:** Bei verfügbarer Verbindung erfolgen Statusabgleich und mögliche P2P-Teilnahme automatisch. Der Nachweis belegt keine dauerhafte Hintergrund-Erreichbarkeit.
13. **Blockierung:** Blockierte Accounts sehen einander weder Profile noch Pees oder Kartenmarkierungen. Vorhandene Kopien bleiben für berechtigte Dritte als Quelle nutzbar; globale Ungültigkeit und accountbezogene Sperre bleiben getrennt.
14. **Unterstützung und Statistik:** Alle Abonnementsstufen bieten dieselbe Kosmetik. Aggregierte Design-Gesamtzahlen erzeugen keine individuellen Aktivitätstage.
