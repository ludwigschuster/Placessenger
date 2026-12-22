# Offene Architektur- und Produktentscheidungen

Hier dokumentierte Punkte sind **Open**. Sie sind nicht durch diese Liste entschieden. Sicherheitsrelevante Vorschläge siehe [`SECURITY.md`](SECURITY.md), akzeptierte Grenzen siehe [`ARCHITECTURE_BASELINE.md`](ARCHITECTURE_BASELINE.md).

## Fachmodell und Speicherung

- Plattformübergreifendes Feld-/Serialisierungsformat und Versionierung des in ADR-032 festgelegten Domain Models; Discovery-Metadatenprojektion und Identität über die Installationsgrenze hinaus.
- Versionierte Persistenzmigrationen, Speichergrenzen, Retention und Lösch-/Eviction-Verhalten; die iOS-Technologie und der Backup-Ausschluss sind in ADR-034 entschieden.
- Nachrichten-/Metadatenformate, Serialisierung, Schemaevolution und Genauigkeit von Discovery-Geodaten.
- Gültigkeitsnachweise: Format, Aussteller, Laufzeit, Erneuerung, Offline-Nutzung und manipulierte Gerätezeit.
- KeepAlive-Intervalle, Toleranzfristen, Offline-/Gerätewechselverhalten und Wiederherstellung.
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
- Discovery-Radius/-Genauigkeit, Standortnachweis, Sichtbarkeit, geografische Suche und Regeln für Standortbenachrichtigungen. Die vorläufigen Qualitätsgrenzen eines Erstellungs-Fixes stehen in ADR-033. Der native iOS-Core-Location-Dienst ist an den lokalen Pee-Erstellungsablauf angebunden; seine praktische Prüfung auf realen Geräten steht noch aus.
- KeepAlive- und Gültigkeitsfristen einschließlich ADR-028; historische Fristen sind nicht überliefert.

## Plattform und Produkt

- Android-UI-Framework und Mindestversion sowie gemeinsame plattformübergreifende Core-Implementierung; die native Kotlin-Richtung ist in ADR-031 entschieden.
- Native UI-Umsetzung je Plattform, gemeinsame Datenformate und Kompatibilitätsregeln.
- Barrierefreiheit, internationale Formate, Offline-Erlebnis und Datenschutztexte.
- Soziale Funktionen: Freundschaften, Gruppen, Kontakte, Follower und Privatsphäre.
- Benachrichtigungstrigger, Häufigkeit, Opt-in, Hintergrundmechanismen und Schutz vor Engagement-Manipulation.

## Diskutierte Vorschläge – nicht beschlossen

Tombstones, digitale Signaturen, kryptografische Identitäten, Löschbestätigungen regelkonformer Clients und aggregierte Überwachung von Löschvorgängen sind zu bewertende Vorschläge. Konkrete Schlüsselverwaltung, Kryptografie, Replikationsstrategie und Gültigkeitsintervalle sind ebenfalls nicht festgelegt. Entscheidungen benötigen Sicherheits-/Datenschutzbewertung, nachvollziehbare Begründung und gegebenenfalls ein Proposed ADR.
