# ADR-043 – Erste vernetzte iOS-Nutzungsversion

- **Status:** Accepted
- **Datum:** 24./25. Dezember 2026
- **Entscheidung:** Projektinhaber
- **Herkunft:** Ausdrücklicher Beschluss der Dokumentationsübergabe vom 24./25. Dezember 2026.

## Kontext

Die erste vernetzte Nutzungsversion soll iOS zuerst und vollständig genug bereitstellen, um echte Ortsgespräche in einem geschlossenen Testerkreis zu erproben.

## Entscheidung

1. Der erste vernetzte Umfang wird ausschließlich für iOS umgesetzt.
2. Android folgt später auf derselben fachlichen Grundlage.
3. Der erste Inhaltstyp ist Text. Reaktionen bestehen aus einer kleinen festen Auswahl von Emojis und Pfoten-Symbolen; es gibt keine echten Fotos in diesem Umfang.
4. Zielumfang B umfasst:
   - Text-Pees am aktuellen Ort erstellen;
   - Pees ortsbezogen entdecken und bewusst abrufen;
   - ausstehende berechtigte Downloads nachholen;
   - gültige Kopien zwischen Teilnehmergeräten weitergeben;
   - eigenständige Antwort-Pees am festen Gesprächsort veröffentlichen;
   - Unterhaltungen mit Reaktionen als Sammelabruf anfordern;
   - berechtigte Stände bei wiederholtem Besuch erweitern;
   - Aktivität aus der Entfernung anzeigen;
   - abhängige Reaktionen erstellen und zurücknehmen;
   - Gültigkeit, Widerruf, Offline-Prüfung und Autorenkontrolle konsistent behandeln.
5. Umfang B ist das Ziel, nicht ein automatisch verkleinertes P2P-Proof-of-Concept.
6. Vollständige Social-Oberflächen für Folgen und bestätigte Verbindungen sowie Monetarisierung und Statistik sind spätere Ausbauschritte.
7. Der geschlossene externe Testerkreis wird ausschließlich aus persönlich bekannten Personen gebildet und technisch in App Store Connect als externe TestFlight-Testgruppe geführt.
8. Diese Dokumentation ändert keine Tester, versendet keine Einladungen und erteilt keine Freigabe für Builds.

## Konsequenzen

Meldung und Blockierung müssen vor einer externen nutzergenerierten TestFlight-Beta mindestens ausreichend behandelt werden. Die konkrete Store-Anforderung ist vor der Einreichung zu prüfen.

Technische Erfolgskriterien, reale Geräteumgebung, P2P-Transport, Betriebsmittel, Datenschutzprüfung und App-Review-Prozess bleiben nachweisbare Umsetzungs- und Abnahmeschritte.

## Offene Punkte

- Exakte Reaktionsauswahl und Assets.
- Mindestmoderation und Meldungsweg.
- P2P-, Transport- und Hintergrundstrategie.
- Testumgebung und Erfolgskriterien.
- App-Review- und TestFlight-Dokumentation.

## Verwandte ADRs

ADR-029 bis ADR-042, insbesondere ADR-039 bis ADR-042.
