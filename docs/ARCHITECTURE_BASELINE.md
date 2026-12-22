# Architekturgrundlagen (maßgebliche akzeptierte Entscheidungen)

Dieses Dokument hält vom Projektinhaber bestätigte Produkt-/Architekturentscheidungen fest. **Accepted** bedeutet akzeptierte fachliche Grundlage, nicht implementiert und nicht automatisch eine technische Detailentscheidung. Historisch eindeutig zugeordnete Beschlüsse stehen zusätzlich als rekonstruierte ADRs in [`adr/`](adr/README.md). Unbekannte ADR-Titel oder Inhalte werden nicht erfunden.

## Akzeptierte, nummerierte Grundlagen

- **ADR-001 – Projektname (Accepted):** Projekt und Produkt heißen Placessenger; Verbindung von realen Orten und digitalen Nachrichten.
- **ADR-002 – Zielplattformen (Accepted):** iOS und Android. Die spätere native Entwicklungsentscheidung für Swift/SwiftUI und Kotlin ist in ADR-031 dokumentiert; eine gemeinsame Core-Technologie ist nicht festgelegt.
- **ADR-003 – Ortsgebundene Kommunikation (Accepted):** Pees sind an reale geografische Orte gebunden. Discovery bleibt ortsbezogen; eine bereits bewusst abgerufene gültige lokale Kopie darf gemäß ADR-032 auch außerhalb des Ursprungsorts gelesen werden. Erstellungs-Fixgrenzen siehe ADR-033; Discovery-Entfernung/-Genauigkeit, Zugriffsradius und Sichtbarkeit bleiben offen.
- **ADR-004 – Dezentrale Inhaltspeicherung (Accepted):** Inhalte werden ausschließlich auf Teilnehmergeräten gespeichert; kein zentrales Backend als dauerhafter oder temporärer Inhaltspeicher. Die iOS-Persistenz und der Backup-Ausschluss wurden durch ADR-034 konkretisiert; Verschlüsselung, Migration und Geräteübertragung bleiben offen.
- **ADR-005 – Zentrales Metadatenverzeichnis (Accepted):** Backend darf Metadaten und Verwaltungsinformationen verwalten, nicht Nachrichteninhalte. Ursprünglich erwogen: Standort, Zeitstempel, Benutzername/Autorenreferenz. Zulässige Felder und Schema müssen noch bestimmt werden.
- **ADR-006 – Bewusster Inhaltsabruf (Accepted):** Inhalte werden erst nach bewusster Benutzerinteraktion abgerufen; durch ADR-029 weiter eingeschränkt.
- **ADR-007 – Soziale Vernetzung (Accepted):** Vernetzung ist vorgesehen. Freundschaften, Gruppen, Follower, Kontakte und Sichtbarkeit sind offen.
- **ADR-008 – Standortbasierte Benachrichtigungen (Accepted, konzeptionell):** grundsätzlich vorgesehen; Trigger, Frequenz, Berechtigungen und Hintergrundmechanik offen, keine manipulative Nutzung.
- **ADR-009 – Ende-zu-Ende-Verschlüsselung (Proposed):** wurde vorgeschlagen, ist kein akzeptierter technischer Beschluss. Identität, Schlüsselverwaltung, Austausch, Empfänger/Berechtigungen, Protokolle, lokale Verschlüsselung und Wiederherstellung offen.
- **ADR-010 – Übertragungsprotokoll (Open):** P2P-Technologie offen; Interoperabilität, NAT Traversal, Mobil-Erreichbarkeit, Hintergrundausführung, Relay, Energie und Sicherheit untersuchen. Relays dürfen keine zentrale Inhaltsdatenbank entstehen lassen.
- **ADR-011 – Mobile Implementierung (historisch Open/teilweise konkretisiert):** ADR-031 dokumentiert die spätere Entscheidung für eigenständige native Implementierungen mit Swift/SwiftUI und Kotlin. Android-UI-Framework und gemeinsame Core-Technologie bleiben offen.
- **ADR-012 – Backend-Technologie (historisch Open):** Durch ADR-035 teilweise konkretisiert; Framework, Authentifizierung und weitere nicht dort entschiedene Details bleiben offen.
- **ADR-013 – Dezentrale Replikation (Accepted):** Kopien auf mehreren Teilnehmergeräten können Verfügbarkeit erhöhen; durch ADR-029 nur nach bewusstem Abruf. Faktor, Dauer, Grenzen und Peer-Wahl offen.
- **ADR-014 – Inhaltsabruf von anderen Geräten (Accepted):** Abruf darf von einem anderen geeigneten Gerät mit zulässiger Kopie kommen, nicht ausschließlich vom Autorengerät. Peer-Auswahl, Autorisierung, Integrität und Validierung offen.
- **ADR-015 – Globaler Kill Switch/Widerruf (Accepted):** Autor kann eigenen Pee widerrufen; regelkonforme Clients sollen Widerruf durchsetzen. Keine Garantie gegen externe/manipulierte Kopien.
- **ADR-016 – Zentrale Gültigkeitsverwaltung (Accepted):** Backend darf Gültigkeit/Alive-Verwaltung prüfen, aber keine Inhalte speichern. `isAlive` ist kein festgelegtes Schema; mit zeitlich befristeten Nachweisen abstimmen.
- **ADR-017 – Synchronisierte Löschung (Accepted):** regelkonforme Geräte sollen widerrufene/ungültige Kopien unzugänglich machen oder löschen. Offline-Verzögerungen und Gültigkeitsfristen berücksichtigen; keine absolute Garantie für Screenshots, Backups oder manipulierte Clients.
- **ADR-029 – Passive Replikation (Accepted, verbindlich):** keine ungefragten vollständigen Downloads oder Hintergrundreplikation fremder Pees. Replikation erst nach bewusster Interaktion; Metadaten-Discovery kann separat stattfinden. Konkretisiert ADR-006 und begrenzt ADR-013.
- **ADR-030 / Product Principle 001 – Real Life (inhaltlich Accepted; ID war Vorschlag):** echtes Leben, Bewegung, Entdeckung und Begegnung stehen im Mittelpunkt; Smartphone ist Werkzeug. Die drei deutschen Leitgedanken aus [`PRODUCT_VISION.md`](PRODUCT_VISION.md) sind maßgeblich. *Real Life First* bleibt interner Arbeitstitel, kein öffentlicher Claim.
- **ADR-031 – Monorepo und native Entwicklungsumgebung (Accepted):** Ein Repository für die eigenständigen nativen Apps, zukünftiges Backend und Infrastruktur sowie gemeinsame Dokumentation. VS Code mit Copilot ist zentrale Agentenumgebung; Xcode und Android Studio bleiben native Entwicklungsumgebungen.
- **ADR-032 – Pee Domain Model (Accepted):** Unveränderlicher Pee aus getrennten Metadaten und Inhalt, optionalem Titel, Autorenreferenz und unveränderlichem Ursprungsort. Text zuerst; spätere Medien sind vorgesehen. Lokale Kopien sind von Autorenkontrolle und Gültigkeit getrennt; die iOS-Persistenz ist durch ADR-034 konkretisiert, Gültigkeitsregeln bleiben offen.
- **ADR-033 – Standortfix-Qualität bei Pee-Erstellung (Accepted, vorläufig zu validieren):** höchstens 25 m horizontale Unsicherheit und 10 s Fix-Alter zum Veröffentlichungszeitpunkt; 5 m sind ein Ziel, kein Muss. Die Fix-Erfassung wartet höchstens 20 s und darf weder Discovery-Radius noch Pee-Gültigkeit oder KeepAlive verändern.
- **ADR-034 – Lokale Persistenz und Backup-Verhalten (Accepted):** iOS verwendet SwiftData ohne CloudKit hinter einer Domain-unabhängigen Repository-Schnittstelle. Eigene und bewusst abgerufene fremde Pee-Daten werden vom regulären OS-/Cloud-Backup ausgeschlossen; die lokale, versionierte Datenbank ist nicht verschlüsselt, daher ist gerätegebundene Verschlüsselung Voraussetzung vor produktiver Nutzung.
- **ADR-035 – Backend-Technologie und Infrastrukturstrategie (Accepted):** Go, PostgreSQL/PostGIS, modularer Monolith, REST/JSON und OpenAPI; getrennte Backend- und Datenbankcontainer mit Docker Compose. Private Synology-Entwicklung, netcup VPS für externe Tests vorgesehen; produktives Hosting und weitere Betriebs- und Sicherheitsfragen bleiben offen. Keine zentrale Inhaltsdatenbank, auch nicht temporär oder verschlüsselt. Eine technische Foundation ist vorhanden; Container- und Datenbankbetrieb sind noch nicht validiert.

## Weitere akzeptierte Grundlagen ohne gesicherte historische ADR-Nummer

Die folgenden Punkte sind akzeptiert, aber ihre Zuordnung zu Nummern 018–028 ist nicht sicher rekonstruierbar:

- **Zentrales Peer-Verzeichnis:** Backend findet geeignete Peers über nur notwendige Metadaten; IDs, Erreichbarkeit, Datenschutz, Aktualisierung und Verbindung offen.
- **Author KeepAlive:** Autor erhält Gültigkeit; Ausbleiben soll automatischen Widerruf auslösen. Intervalle, Toleranz, Offline, Gerätewechsel, Identitätswiederherstellung und Authentifizierung offen.
- **Zeitlich begrenzte Gültigkeitsnachweise:** sollen unbegrenzte Nutzung lokaler Kopien ohne gültigen Nachweis verhindern. Format, Aussteller, Signatur, Laufzeit, Erneuerung, Ablauf und Gerätezeit offen.
- **Grenzen der Datenhoheit:** regelkonforme Clients setzen Widerruf um; absolute Löschung außerhalb kontrollierter App technisch nicht zusicherbar.

Historisch sind ADR-020, ADR-022 und ADR-023 als Accepted bekannt; konkrete Titel und Inhalte fehlen. Mit ADR-028 verknüpfte konkrete Fristen sind offen. Keine Rekonstruktion oder Neunummerierung ohne Projektinhaber.

## Vorschläge ohne Beschluss

Tombstones, Signaturen, kryptografische Identitäten, Löschbestätigungen regelkonformer Clients, aggregierte Löschüberwachung, konkrete Schlüsselverfahren/-protokolle, konkrete Replikationsstrategien und Gültigkeitsintervalle sind Vorschläge zur Prüfung, nicht implementierte oder beschlossene Details. Siehe [`OPEN_DECISIONS.md`](OPEN_DECISIONS.md) und [`SECURITY.md`](SECURITY.md).
