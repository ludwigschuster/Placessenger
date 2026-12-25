# Offene Architektur- und Produktentscheidungen

Hier dokumentierte Punkte sind **Open**. Sie sind nicht durch diese Liste entschieden. Sicherheitsrelevante Vorschläge siehe [`SECURITY.md`](SECURITY.md), akzeptierte Grenzen siehe [`ARCHITECTURE_BASELINE.md`](ARCHITECTURE_BASELINE.md).

## Fachmodell und Speicherung

- Die fachlichen Freigaben aus ADR-039 bis ADR-042 sind Teil des Zielmodells: 50-m-Abruf, feste Gesprächsorte, 180-Tage-Standard, veränderliche Ausnahme pro Pee, sieben Tage Offline-Prüfung und öffentliche Pees sind entschieden. Die sozialen Grundregeln aus ADR-040 einschließlich einseitigem Folgen, bestätigten Verbindungen, öffentlichen Beziehungslisten, beidseitiger Blockierung und erhaltener Weiterverteilung vorhandener Kopien an berechtigte Dritte sind ebenfalls beschlossen. Offen bleiben bei diesen Beschlüssen ausschließlich konkrete technische und gestalterische Details wie Sichtbarkeitsgranularität, Darstellung, Synchronisierung und Zustandsübergänge.
- Plattformübergreifendes Feld-/Serialisierungsformat und Versionierung des in ADR-032 festgelegten Domain Models; Discovery-Metadatenprojektion und Identität über die Installationsgrenze hinaus.
- Versionierte Persistenzmigrationen, Speichergrenzen, Retention und Lösch-/Eviction-Verhalten; die iOS-Technologie und der Backup-Ausschluss sind in ADR-034 entschieden.
- Nachrichten-/Metadatenformate, Serialisierung, Schemaevolution und Genauigkeit von Discovery-Geodaten.
- Gültigkeitsnachweise: Format, Aussteller, Laufzeit, Erneuerung und Manipulation; die 180-Tage-Inaktivitätsregel und die sieben Tage Offline-Prüfung sind fachlich entschieden.
- Technische Lebenszeichen, KeepAlive-Nachweise, Toleranzfristen, Gerätewechselverhalten und Wiederherstellung.
- Löschung, Tombstones (Vorschlag), Widerrufspropagation, Löschbestätigungen (Vorschlag) und Grenzen nicht erreichbarer Clients.
- Replikationsfaktoren, Speicherfristen/-limits, Auswahl geeigneter Peers; Umsetzung muss ADR-029 respektieren.

## Identität, Sicherheit und Kommunikation

- Identitäts- und Authentifizierungsmodell, Autorisierung, Empfänger- und Sichtbarkeitsmodell.
- Kryptografische Identitäten, Signaturen, E2E-Verschlüsselung, Schlüsselverwaltung, Austausch, Gerätewechsel und Wiederherstellung.
- Konkrete gerätegebundene Verschlüsselung und Schlüsselverwaltung sensibler lokaler Pee-Daten (ADR-034: Voraussetzung vor produktiver Nutzung).
- Gerätemigration ist ein wichtiger späterer Entwicklungsmeilenstein: direkte Übertragung soll bewusst und autorisiert erfolgen. Autorisierung, Ablauf, Interoperabilität und Fehlerverhalten bleiben offen (ADR-034); bis zur Umsetzung ist der Verlust lokaler Pee-Daten bei Geräteverlust oder Deinstallation ausdrücklich akzeptiert. Keine automatische Wiederherstellung sensibler Pee-Daten auf neuen Geräten.
- Praktische Verifikation des SwiftData-Backup-Ausschlusses auf realen iOS-Geräten und anhand tatsächlicher Betriebssystem-/Cloud-Backups.
- Konkrete sichere Protokolle und Verfahren; keine eigenen Algorithmen.
- P2P-Technologie, Peer Discovery, Identifikatoren, Verbindung, NAT Traversal, Hintergrundkommunikation und Plattforminteroperabilität.
- Relay-Strategie, Verfügbarkeit, Vertrauen, Missbrauchsresistenz und Sicherstellung, dass keine zentrale Inhaltsdatenbank entsteht.
- Integritätsprüfung und Validierung kopierter Inhalte.

## Backend, Datenschutz und Betrieb

- Backend-Framework und fachliche API-Verträge; produktives Hosting, Skalierungsplattform, HTTPS-Reverse-Proxy und öffentliche Netzwerkarchitektur. Go, PostgreSQL/PostGIS, REST/JSON, OpenAPI, Docker Compose und die vorgesehenen Entwicklungs-/Testumgebungen sind durch ADR-035 entschieden. Eine technische Foundation mit zwei Betriebsendpunkten ist vorhanden; Container- und Datenbankbetrieb sind noch nicht validiert.
- Backend-Datenaufbewahrung und Backup-Verhalten, Betriebsüberwachung und Verfügbarkeitsanforderungen sowie Authentifizierungsinfrastruktur.
- Exakte zulässige Metadaten, Aufbewahrung, Zugriff, Protokollierung, Löschung und Datenschutzfolgen.
- Zentrales Peer-Verzeichnis: Identifikatoren, Erreichbarkeitsdaten, Aktualisierung und minimale Disclosure.
- Missbrauchsprävention, Moderation, Meldungen, Blockierung und sichere Konfliktbehandlung.
- Größere Discovery-Radius/-Genauigkeit, Standortnachweis beim Abruf, Sichtbarkeit, geografische Suche und Regeln für Standortbenachrichtigungen. Der 50-m-Abruf ist durch ADR-039 entschieden; genaue Abrufortprüfung und größere Discovery bleiben offen. Die vorläufigen Qualitätsgrenzen eines Erstellungs-Fixes stehen in ADR-033. Der native iOS-Core-Location-Dienst ist an den lokalen Pee-Erstellungsablauf angebunden; seine praktische Prüfung auf realen Geräten steht noch aus.
- Technische Lebenszeichen-, Nachweis- und KeepAlive-Verfahren; historische konkrete Gültigkeitsfristen sind nicht überliefert.

## Plattform und Produkt

- Android-UI-Framework und Mindestversion sowie gemeinsame plattformübergreifende Core-Implementierung; die native Kotlin-Richtung ist in ADR-031 entschieden.
- Native UI-Umsetzung je Plattform, gemeinsame Datenformate und Kompatibilitätsregeln.
- Barrierefreiheit, internationale Formate, Offline-Erlebnis und Datenschutztexte.
- Soziale Funktionen: Freundschaften, Gruppen, Kontakte, Follower und Privatsphäre.
- Benachrichtigungstrigger, Häufigkeit, Opt-in, Hintergrundmechanismen und Schutz vor Engagement-Manipulation.

## Diskutierte Vorschläge – nicht beschlossen

Tombstones, digitale Signaturen, kryptografische Identitäten, Löschbestätigungen regelkonformer Clients und aggregierte Überwachung von Löschvorgängen sind zu bewertende Vorschläge. Konkrete Schlüsselverwaltung, Kryptografie, Replikationsstrategie und technische Lebenszeichen-/Nachweisintervalle sind ebenfalls nicht festgelegt. Die fachlichen 180-Tage- und sieben Tage-Fristen sind hingegen durch ADR-041 entschieden. Entscheidungen benötigen Sicherheits-/Datenschutzbewertung, nachvollziehbare Begründung und gegebenenfalls ein Proposed ADR.

## Nach der Produktübergabe vom 24./25. Dezember 2026 zu ergänzende technische Fragen

- P2P-Transport, NAT-Traversal, Signaling, Push-/Hintergrundstrategie, Relay-Zulassung und flüchtige Pufferung.
- Identität, Authentifizierung, Gerätewechsel, Schlüssel, Gültigkeitsnachweise und server-/gerätespezifische Berechtigungsprüfung.
- Discovery-Reichweite außerhalb des 50-m-Bereichs, Metadaten, Karten-/Suchprojektion und Manipulationsschutz des Abruforts.
- Unterhaltungskennung, gemeinsamer Ortsanker, Aufbewahrung und Verweise nach Wegfall des ersten Pee.
- Stichtagssemantik für Sammelabrufe, verspätete Metadaten und gleichzeitige Veröffentlichungen.
- Statusabgleich, Cache, Weitergabe bei veraltetem Prüfstatus und nicht erreichbare Gültigkeitsdienste.
- Zustände beim Inaktivitätsablauf und bei Rückkehr des Autors; kein Reaktivieren terminal widerrufener Pees.
- Accountlöschung bei Pees mit Ausnahme vom Inaktivitätsablauf.
- Speichergrenzen, lokale Entfernung, Eviction und Verlust einer Kopie.
- Anzahl und Änderung von Reaktionen, Reaktionsauswahl, Metadaten und Autor-Inaktivität.
- Granularität der Beziehungssichtbarkeit, Verbindungsbestätigung und Beziehungen beim Blockieren/Entsperren.
- Aktivitätshinweis als Kennzeichen oder mit Anzahl, Frequenz und Hintergrundmechanik.
- Moderation und Meldung missbräuchlicher Inhalte für die geschlossene externe TestFlight-Beta.
- Aboprodukte, Store-Review, kosmetische Veröffentlichung, Abo-Endzustände und Zahlungswiederherstellung.
- Datenschutz- und Einwilligungsprüfung der Profilgestaltungsstatistik und anderer Metadatenflüsse.
- Gamification über freiwillige kosmetische Anerkennung hinaus.
