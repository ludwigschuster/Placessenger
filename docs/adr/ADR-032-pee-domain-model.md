# ADR-032 – Pee Domain Model

- **Status:** Accepted
- **Datum:** 22. Dezember 2026
- **Entscheidung:** Projektinhaber
- **Herkunft:** Domain-Model-Vorschlag in der Sitzung am 22. Dezember 2026 freigegeben.

## Kontext

Der bestehende iOS-Code enthält ein sitzungsbasiertes Demo-Modell, aber kein vollständiges fachliches Pee-Modell. Der erste funktionale Schritt soll einen Pee mit Text am aktuellen geografischen Standort des Autors erstellen und dauerhaft lokal speichern. Discovery, Transport, Backend und eine zentrale Inhaltsablage sind nicht Teil dieses Schritts.

Die fachlichen Grenzen aus ADR-003 bis ADR-006 und ADR-013 bis ADR-017 sowie ADR-029 gelten. Medienformate, genaue Discovery-Metadaten, Identität, Gültigkeitsnachweise und lokale Persistenztechnologie waren in den bestehenden Grundlagen nicht vollständig festgelegt.

## Entscheidung

### Fachliche Entitäten

- **Pee:** unveränderliche logische Veröffentlichung mit eigener `PeeID`, Metadaten, Inhalt, Autor-Referenz und Ursprungsort. Im ersten Schritt gibt es keinen getrennten Draft-Ablauf: das Speichern der Erstellung veröffentlicht den Pee im lokalen Produktkontext. Das bedeutet noch keine netzwerkweite Sichtbarkeit.
- **Pee-Metadaten:** `PeeID`, `AuthorID`, Ursprungsort, Veröffentlichungszeitpunkt und optionaler Titel. Eine spätere Discovery-Nachricht ist eine ausdrücklich festzulegende Projektion dieser Metadaten; die lokale Metadatenstruktur ist keine Freigabe, alle Felder zentral offenzulegen.
- **Pee-Inhalt:** vom Metadatensatz getrennt. Der erste unterstützte Inhalt ist Text. Text, Bild, Audio und Video sind die vorgesehene schrittweise Produktentwicklung; Medien-Payloads, Formate und Limits sind nicht Teil des ersten Schritts.
- **Autorenidentität:** opake, installationslokale `AuthorID` im ersten lokalen MVP. Sie ist weder Account noch Authentisierung, kryptografische Identität oder plattformübergreifende Identität. Anzeigename ist nicht der Identitätsschlüssel.
- **Geografischer Standort:** unveränderlicher Ursprungsort als Koordinaten mit Messzeitpunkt und horizontaler Genauigkeit. Ein Pee darf nur am aktuellen Standort des Autors erstellt werden. Zulässiges Alter und Genauigkeit waren bei diesem Beschluss offen; sie wurden anschließend vorläufig in ADR-033 festgelegt.
- **Autorenkontrolle:** vom Pee-Inhalt getrennter Lebenszykluszustand. Ein veröffentlichter Pee kann nicht editiert werden. Widerruf ändert nicht den ursprünglichen Inhalt; eine erneute Erstellung ist ein neuer Pee mit neuer `PeeID`.
- **Lokales Replikat:** lokale Kopie eines Pee mit Bezug auf dessen `PeeID`, Speicherzeitpunkt und Kopienart (`authorOriginal` oder bewusst abgerufen). Der Inhalt bleibt ausschließlich auf Teilnehmergeräten. Nur eine bewusste Benutzerinteraktion darf eine fremde Kopie erzeugen; ein Replikat ist keine Autorität für Gültigkeitsverlängerung.
- **Gültigkeitsinformation:** fachlich getrennt von Veröffentlichungszustand und lokaler Speicherung. Autorenwiderruf und spätere autorabhängige Gültigkeit müssen auch auf Replikaten durchgesetzt werden. Konkrete Zustände, Nachweise, Fristen, KeepAlive und Offline-Semantik bleiben offen; das erste lokale Modell behauptet weder unbegrenzte noch globale Gültigkeit.

### Invarianten

1. Nach Veröffentlichung bleiben Inhalt, Titel, Autor und Ursprungsort unverändert.
2. Der Erstellungsstandort stammt vom aktuellen Standort des Autors; es gibt keinen Demo- oder manuell gewählten Standort als Ersatz.
3. Der optionale Titel ist Metadatum; der Textinhalt ist separat und im ersten Schritt erforderlich.
4. Discovery am Ursprungsort und Lesen sind getrennte Vorgänge. Bereits bewusst abgerufene lokale Kopien dürfen außerhalb des Ursprungsorts gelesen werden, solange eine gültige lokale Kopie vorliegt. Diese Regel hebt weder die Standortbindung noch die noch offenen Discovery-Radien auf.
5. Lokale Kopien verlängern oder erneuern die vom Autor abhängige Gültigkeit nicht. Widerruf und Ablauf unterbinden regelkonforme Anzeige und weitere Verteilung nach Kenntnis.
6. Backend darf keine Pee-Inhalte speichern. Die spätere Discovery-Projektion und die dafür zulässigen Metadaten benötigen eine separate, minimale Festlegung.

## Native Swift-Ableitung

Das Domain Model soll aus plattformunabhängig gedachten Werttypen bestehen, etwa `PeeID`, `AuthorID`, `PeeMetadata`, `PeeContent.text`, `GeoLocation`, `Pee` und `LocalPeeReplica`. Der Standortadapter kann Core Location verwenden, aber `CLLocation` ist kein Domain-Typ. Persistenzimplementierung und Storage-Technologie werden separat gewählt.

Bestehende Mockfelder wie `isOwn`, `authorName`, `validUntil`, `hasImagePlaceholder` und der fest codierte Demo-Standort sind keine Domain-Invarianten. Insbesondere sind die Demo-Gültigkeitsdauern keine Produktfristen.

## Vor der ersten lokalen Erstellung und Speicherung zu entscheiden

Die zunächst offenen Anforderungen an Alter und Genauigkeit des Erstellungs-Standortfixes wurden durch ADR-033 vorläufig festgelegt und müssen auf realen Geräten technisch validiert werden. Core-Location-Integration und Fehlerbehandlung bleiben Implementierungsschritte.

- Lokale Persistenztechnologie, Migrationen und Ein-/Ausschluss der Pee-Inhalte in Betriebssystem-/Cloud-Backups.

Discovery-Metadatenprojektion, über Installationen hinausgehende Identität, Gültigkeitsnachweise und konkrete Medienformate sind spätere Spezifikationen; sie blockieren den lokalen Text-Pee-Schritt nicht und werden hier nicht vorweggenommen.

## Verwandte ADRs

ADR-003, ADR-004, ADR-005, ADR-006, ADR-013, ADR-014, ADR-015, ADR-016, ADR-017, ADR-020, ADR-021, ADR-023, ADR-028, ADR-029 und ADR-033.

## Nachtrag

Die bei Annahme noch offene iOS-Persistenz- und Backup-Entscheidung wurde durch ADR-034 – Lokale Persistenz und Backup-Verhalten akzeptiert. Diese Ergänzung ändert keine fachlichen Invarianten dieses Domain Models; plattformübergreifende Persistenz- und Serialisierungsfragen bleiben offen.
