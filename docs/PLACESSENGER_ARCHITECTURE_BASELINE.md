# Placessenger – Architecture Baseline

**Stand:** 17.12.2026  
**Dokumenttyp:** Konsolidierte Entscheidungs- und Anforderungsgrundlage  
**Status:** Rekonstruktion des bisherigen Projektgesprächs; keine neue Entscheidungsrunde  
**Zielplattformen:** iOS und Android

## 1. Zweck, Verbindlichkeit und Quellen

Dieses Dokument führt sämtliche im zugänglichen bisherigen Architektur- und Produktgespräch aufgestellten ADR-Nummern und Titel zusammen. Es unterscheidet Entscheidungen des Auftraggebers (Ludwig Schuster) von Vorschlägen des Assistenten und von technischen Rahmenbedingungen. Die Zusammenfassung ist als Grundlage für Implementierung, weitere ADRs und Coding-Agenten gedacht; sie macht offene Fragen nicht zu Entscheidungen.

### Statuskonvention

- **Beschlossen:** ausdrücklich durch Ludwig entschieden/bestätigt oder unmittelbar und eindeutig Bestandteil seiner formulierten Anforderungen.
- **Empfohlen:** vom Assistenten empfohlen, keine nachweisbare ausdrückliche Freigabe.
- **Vorgeschlagen:** diskutierter Entwurf bzw. Option, keine Freigabe.
- **Offen:** Entscheidung ausstehend; eine Teilentscheidung kann bereits vorliegen.
- **Historischer Status:** Originalangabe der jeweiligen ADR-Tabelle; diese ist kein eigenständiger Nachweis einer Nutzerfreigabe. Wo sich die Bedeutung einer Nummer geändert hat, werden beide Originaltitel und ihr jeweiliger sachlicher Status ausgewiesen.

### Quellen und zeitliche Reihenfolge

| Kürzel | Ursprung |
|---|---|
| G1 | Erste Beschreibung der App und erste ADR-Tabelle (ADR-001–012) |
| G2 | Wiederholte Beschreibung der App, zweite ADR-Tabelle (ADR-001–013) |
| G3 | Zustimmung zur Replikation und Einführung des Kill Switch; dritte ADR-Tabelle (ADR-013–021) |
| G4 | Zustimmung zu Kill Switch, autorabhängigem KeepAlive/Gültigkeitszertifikat und zentralem Peer-Verzeichnis; vierte ADR-Tabelle (ADR-013–028) |
| G5 | Ausdrücklicher Beschluss passiver Replikation (ADR-029) |
| G6 | Marken-, Namens-, Manifest- und Designgespräch; ausdrückliche Zusammenfassung der Produkt- und Datenhoheitsprinzipien durch Ludwig |
| E1 | Ergänzende Datei `ADR-Entwurf-P2P-Architektur.md`, 13.12.2026; ausdrücklich Entwurf, nicht beschlossen |
| K1 | Ergänzender verfügbarer Projektkontext zur nativen Entwicklung (SwiftUI/Kotlin, Xcode/Android Studio, GitHub/Copilot/TestFlight); kein vollständiges Wortprotokoll des separaten Implementierungschats |

Die vollständigen Nachrichten des hier verfügbaren Planungsdialogs sind die Primärquelle. E1 wird separat als Entwurf referenziert; K1 ist ergänzender Kontext. Eine lückenlose Prüfung sämtlicher anderer Projektchats ist mit diesem Quellenbestand nicht gewährleistet. Es wurden keine zusätzlichen Nutzerfreigaben unterstellt.

### Historische Nummernkollisionen

G1 und G2 verwenden ADR-006 bis ADR-012 in teilweise anderer Bedeutung; ADR-013 bezeichnet in G2 das Verfügbarkeitskonzept, ab G3 die dezentrale Replikation. Diese Konflikte waren bereits in den ursprünglichen Tabellen vorhanden. Sie werden **nicht** durch stille Umnummerierung aufgelöst. Die jeweils zuletzt verwendeten Titel stehen als Hauptüberschrift; frühere Originaltitel stehen darunter als historische Belegung mit eigenem Status. Kein historisches Thema geht verloren. Für spätere Referenzen an kollidierende ADRs stets Nummer **und Titel** angeben. Eine endgültige Bereinigung des ADR-Registers erfordert eine separate Freigabe.

## 2. Produktvision und verbindliche Grundprinzipien

### 2.1 PP-001 – philosophische/strukturelle Grundlage

**Status: Beschlossen (Inhalt), interne Benennung nicht abschließend festgelegt.**

Marshall McLuhans „The medium is the message“ ist eine strukturelle Grundidee, an der sich alle weiteren Entscheidungen orientieren. Ludwigs Formulierung:

> Nicht das Telefon ist das Erlebnis, das Erlebnis ist das Erlebnis.

Das Smartphone soll Werkzeug für echtes Leben und echte Kontakte sein. Die App verbindet durch ihre Funktionsweise Menschen mit realen Orten und miteinander. Daraus folgt als Entscheidungsfilter: Unterstützt eine Funktion reale Begegnungen, Bewegung und Entdeckung, respektiert sie Selbstbestimmung, und wäre sie auch sinnvoll, wenn sie die Bildschirmzeit senkt?

Der Assistent bezeichnete dieses Prinzip zunächst als „Real Life First“ (PP-001, zeitweise auch als ADR-030 / Product Principle 001 vorgeschlagen). Ludwig lehnte ausdrücklich „irgendwas first“ für die Markenkommunikation ab; das philosophische Prinzip bleibt verbindlich. „Das Leben findet draußen statt“ war ein Vorschlag zur internen Umbenennung; keine ausdrückliche Freigabe dieses internen Titels. Es ist kein zusätzlich nummerierter, formal freigegebener ADR-030 nachweisbar.

**Abgeleitete Leitlinien (Empfehlungen, keine einzeln beschlossenen Verbote):** keine endlose globale Timeline; keine Optimierung auf Bildschirmzeit; natürliche statt auf Aufmerksamkeit maximierte Entdeckung; bedeutungsvolle Interaktion statt Engagement um jeden Preis. Produkt-, UX-, Datenschutz-, Architektur-, Implementierungs-, Geschäftsmodell- und Marketingentscheidungen sind am Grundprinzip zu messen.

### 2.2 Fachliche Produktanforderungen

| Anforderung | Status / Herkunft |
|---|---|
| Nachrichten an der aktuellen geografischen Position erstellen und an diesem Ort hinterlassen | Beschlossen (G1/G2) |
| Andere Nutzer entdecken Pees ortsbezogen; bereits bewusst abgerufene gültige lokale Kopien sind auch außerhalb des Orts lesbar | Ursprüngliche Ortsbindung beschlossen (G1/G2); Off-site-Lesen durch ADR-032 konkretisiert; Nähe/Radien noch offen |
| Vernetzung von Nutzern und bewegungsabhängige Hinweise auf Pees vernetzter Nutzer | Beschlossen (G1/G2); genaue soziale Semantik offen |
| Zunächst nur Metadaten abrufen; Inhalte erst bei bewusster Interaktion | Beschlossen (G1/G2/G5) |
| Inhalte leben ausschließlich auf Teilnehmergeräten, auch nach Replikation; keinerlei persistente Inhaltsablage auf dem Backend, auch nicht verschlüsselt | Beschlossen (G1/G3/G6) |
| Autor kann eigene Pees widerrufen; automatische Beendigung, wenn Autor sich nicht mehr meldet | Beschlossen (G3/G4/G6) |
| Zentrales Verzeichnis der Geräte mit Kopien; Löschfortschritt als Zweck | Beschlossen (G4/G6); Umsetzung/Anzeige offen |
| Nachrichten als Pee (Singular), Pees (Plural) bezeichnen | Beschlossen (G6) |
| Nachrichten erstellen, lesen und darauf reagieren | Bestandteil der ursprünglichen Produktidee (G1/G2); konkrete Reaktionsformen, Kommentare und Antworten offen |
| Datenhoheit großschreiben und Autorenkontrolle innerhalb regelkonformer Clients gewährleisten | Beschlossen (G6); keine absolute Garantie gegen externe Kopien |

### 2.3 Marke, Story und Design

- **Projektname:** Placessenger bzw. Markenschreibweise `placessenger`; Wortbildung aus Place und Messenger, da echte Orte und Messages verbunden werden.
- **Origin Story (Tatsache, ausdrücklich bestätigt):** Die Idee entstand bei einem Spaziergang mit dem eigenen Hund im Wald. Hunde hinterlassen an Orten Duftmarken, andere entdecken diese später; die Hunde-Analogie erklärt Produktidee und die bewusst freche Bezeichnung Pee/Pees (to pee, lautliche Anspielung auf Peer). Die Geschichte soll später für Markenidentität und Storytelling genutzt werden.
- **Markencharakter:** bewusst etwas frech, humorvoll und menschenbezogen; nicht steif, missionarisch oder belehrend. Keine „… First“-Claims; deutsche Variante auf Deutsch.
- **Bevorzugte Markenbotschaft:** „Die Welt ist kein Feed.“ Ausdrücklich als beste Variante gewählt. „Geh raus. Entdecke das Leben.“ ist die bevorzugte Einladung aus dem bisherigen Manifest, „Deine Welt. Deine Geschichten. Deine Spuren.“ wurde wegen des Augenzwinkerns positiv aufgenommen.
- **Manifest-Entwurf (nicht als endgültiger Wortlaut freigegeben):**

  > Geh raus. Entdecke das Leben.  
  > Die Welt ist kein Feed.  
  > Pack dein Smartphone ein. Lass dich überraschen, was dir begegnet.  
  > Deine Welt. Deine Geschichten. Deine Spuren.

- **Englischer Entwurf:** „Go outside. Discover real life.“ / „The world is not a feed.“ / „Grab your phone. See where life takes you.“ / „Your world. Your stories. Your marks.“ Noch keine verbindliche englische Fassung.
- **Logo-/Icon-Favorit:** dunkles Waldgrün mit dezenten topografischen Linien, weißer Standort-Pin mit dunkelgrüner Hundepfote, drei hellgrüne Signalstriche oben rechts, hellgrüner ovaler Ring unter dem Pin, darunter zweizeilig **Place** (weiß) / **ssenger** (hellgrün). Nutzer bestätigte diese Bild-Text-Variante als bisherigen Favoriten. Die reine zweizeilige Wortmarke war ebenfalls ausdrücklich bevorzugt worden. Noch kein endgültiges Logo oder Designsystem; reduzierte Kleinformatvariante empfohlen.
- **Optionale Produktsprache, nicht beschlossen:** Sniff, Pack, Walk, Flush, Nearby Pees, My Pees, Leave a Pee und weitere spielerische Begriffe waren Vorschläge. Insbesondere `Flush` ist nicht als verbindlicher Name des Kill Switch freigegeben.
- Markenrechtsprüfung und internationale sprachliche Wirkung der Namen sind offen.

## 3. Zielarchitektur und Datenhoheit

Die Ausdrucksweise „Inhalte nie online“ bezeichnet hier keine Verweigerung von Internetübertragung, sondern das verbindliche Prinzip, dass Teilnehmergeräte die einzigen persistenten Speicherorte der Pee-Inhalte sind. Internetbasierte P2P-Übertragung kann stattfinden. Signal war ein konzeptionelles Vorbild, kein zu kopierendes Protokoll; der Ansatz unterscheidet sich insbesondere von serverseitigem verschlüsseltem Store-and-forward.

```mermaid
flowchart TB
    A["Autorgerät: Original"] <-->|"Metadaten und Status"| S["Backend: Metadaten, Peer-Verzeichnis, Gültigkeit"]
    B["Lesergerät: gültige Kopie"] <-->|"Metadaten und Status"| S
    C["Weiteres Lesergerät: gültige Kopie"] <-->|"Metadaten und Status"| S
    A -->|"Bewusster Abruf"| B
    B -->|"Bewusster Abruf"| C
    S -.->|"Widerruf / Gültigkeitsabgleich"| A
    S -.->|"Widerruf / Gültigkeitsabgleich"| B
    S -.->|"Widerruf / Gültigkeitsabgleich"| C
```

**Beschlossene Trennung:** zentrale Discovery-/Verwaltungsebene, dezentrale Inhaltsebene, passive Replikation. Backend kennt Standort, Zeitpunkt, Autor/Username und die Zuordnung von Kopien zu Teilnehmergeräten. Gültigkeits- und Widerrufsinformationen kommen funktional dazu. Kein Pee-Inhalt, auch keine verschlüsselten Pee-Inhalte, in persistentem Serverspeicher. Notwendigkeit und Umfang weiterer technischer Metadaten (z. B. Schlüssel, Push-Tokens, Geräte-IDs) sind zu spezifizieren, keine pauschale Freigabe zusätzlicher Datensammlung.

**Vorgeschlagene fachliche Schichten:** Discovery Layer (Auffindung), Content Layer (Übertragung), Identity Layer (Identitäten und Schlüssel), Social Layer (Vernetzung), Location Layer (Standort/Geofencing), Notification Layer (Hinweise). Noch keine verbindliche Modul-, API- oder Deployment-Struktur.

## 4. Konsolidiertes ADR-Register

### ADR-001 – Projektname: Placessenger

- **Status:** Beschlossen. G1/G2: Festgelegt.
- **Entscheidung:** Projektname Placessenger.
- **Begründung:** Verbindet Place und Messenger, Orte und Nachrichten.
- **Konsequenzen:** Einheitliche Projekt- und Produktterminologie.
- **Offene Fragen:** Markenprüfung, endgültige Schreibweise in allen Oberflächen.
- **Änderungen:** In G6 Story und Markencharakter konkretisiert, Name unverändert.

### ADR-002 – Zielplattformen: iOS und Android

- **Status:** Beschlossen. G1: „Unterstützung von iOS und Android“; G2: Festgelegt.
- **Entscheidung:** Beide mobilen Plattformen unterstützen.
- **Begründung:** Ausdrückliches Projektziel.
- **Konsequenzen:** Gemeinsame fachliche Semantik und interoperable Kommunikation erforderlich; plattformspezifische Einschränkungen berücksichtigen.
- **Offene Fragen:** Mindestversionen, Veröffentlichungstermine, Plattformparität und genaue Implementierung.
- **Änderungen:** Ursprünglicher Titel G1 „Unterstützung von iOS und Android“, später „Zielplattformen: iOS und Android“. Ergänzender Kontext K1: native Entwicklung und iOS-Prototyp zuerst; E1 beschreibt Android später. Kein Beschluss aus diesem ADR über zeitgleiche Releases.

### ADR-003 – Ortsgebundene Kommunikation

- **Status:** Beschlossen. G1: „Standortgebundene Nachrichten“; G2: Festgelegt.
- **Entscheidung:** Pee wird mit aktuellem Ort verknüpft; Leser entdecken ihn vor Ort.
- **Begründung:** Reale Umgebung als Kommunikationsmedium; Hundeverhalten als Inspiration.
- **Konsequenzen:** Standortmetadaten und ortsabhängige Entdeckung erforderlich; keine globale Timeline als notwendige Grundlage.
- **Offene Fragen:** Discovery-Radius und -Genauigkeit, Ortung im Hintergrund, Standortnachweis, Indoor-Nutzung, Verhalten beim Verlassen des Ortes und Schutz sensibler Standorte. Qualitätsgrenzen des Erstellungsfixes stehen separat in ADR-033.
- **Änderungen:** G6 philosophisch präzisiert; G1-Titel bleibt historisch erhalten.

### ADR-004 – Dezentrale Speicherung von Nachrichteninhalten

- **Status:** Beschlossen. G1: „Lokale Speicherung der Nachrichteninhalte“; G2: Festgelegt.
- **Entscheidung:** Inhalte liegen nur auf Endgeräten, zunächst beim Autor, später auf bewusst abrufenden Teilnehmergeräten.
- **Begründung:** Datenhoheit und Ausschluss zentraler Inhaltsablage.
- **Konsequenzen:** Verfügbarkeit hängt von erreichbaren Geräten ab; lokale Persistenz, Replikation, Widerruf und Löschung erforderlich. Serverseitiger verschlüsselter Zwischenspeicher als persistente Ablage widerspricht der Entscheidung.
- **Offene Fragen:** lokale Datenbank/Dateispeicher, Verschlüsselung im Ruhezustand, Backups, Schlüssel, Medien, Speichergrenzen, Gerätewechsel.
- **Änderungen:** G3 ergänzt Replikation; G6 bekräftigt ausschließliche Endgerätespeicherung. G1-Titel historisch erhalten.

### ADR-005 – Zentrales Metadatenverzeichnis

- **Status:** Beschlossen. G1: „Backend als Metadatenverzeichnis“; G2: Festgelegt.
- **Entscheidung:** Backend speichert Standort, Zeitstempel und Username/Autor als Discovery-Metadaten, keine Inhalte. Später Peer-Verzeichnis sowie Widerruf/Gültigkeitsverwaltung.
- **Begründung:** Effiziente Auffindung bei minimaler zentraler Datenhaltung.
- **Konsequenzen:** Metadaten bleiben sensibel und können Rückschlüsse auf Beziehungen oder Aufenthalte erlauben. Keine dauerhafte zentrale Speicherung fremder Inhalte.
- **Offene Fragen:** genaue technische Felder, Aufbewahrung, Zugriffsschutz, Abfragegrenzen, Metadatenminimierung, Authentifizierung.
- **Änderungen:** ursprünglicher G1-Titel; G3/G4 ergänzen `isAlive`, Gültigkeit und Peer-Verzeichnis ausdrücklich. G6 bestätigt die Ausnahme bezüglich Besitzerzuordnung.

### ADR-006 – Inhaltsabruf erst bei Interaktion

- **Status:** Beschlossen. G2: Festgelegt.
- **Entscheidung:** Vor Abruf nur Metadaten übertragen; Inhalt erst bei bewusster Interaktion.
- **Begründung:** Ursprüngliche Produktidee; kein unaufgefordertes Laden fremder Inhalte.
- **Konsequenzen:** Discovery und Content-Abruf entkoppeln; kein automatischer Inhalts-Prefetch; Abruf kann fehlschlagen.
- **Offene Fragen:** welche Interaktionen exakt auslösen (Öffnen, Lesen, Antwort, Bookmark); UX bei Nichtverfügbarkeit.
- **Änderungen:** G3 erlaubt Abruf auch vom Peer; G5 präzisiert durch ADR-029.
- **Historische Belegung G1 – „Vernetzung zwischen Benutzern“ (Festgelegt; sachlich beschlossen):** Soziale Vernetzung ist Anforderung, da bewegungsabhängige Hinweise vernetzter Nutzer erwünscht sind. Konsequenz: soziales Beziehungsmodell; offen sind einseitiges Folgen, gegenseitige Freundschaft, Freigaben, Blockieren. In G2 als ADR-007 weitergeführt; keine stillschweigende Umnummerierung in diesem Dokument.

### ADR-007 – Soziale Vernetzung

- **Status:** Beschlossen. G2: Festgelegt.
- **Entscheidung:** Nutzer können sich vernetzen; Hinweise auf Pees dieser Nutzer sind möglich.
- **Begründung:** Reale Kontakte und soziale Entdeckung unterstützen.
- **Konsequenzen:** Beziehungen müssen modelliert und bei relevanten Funktionen berücksichtigt werden.
- **Offene Fragen:** Folgen/Freundschaft, Sichtbarkeit, Gruppen, Blockieren, Kontaktanfragen.
- **Änderungen:** Sachlich entspricht dies „Vernetzung zwischen Benutzern“ aus G1/ADR-006.
- **Historische Belegung G1 – „Standortbasierte Benachrichtigungen“ (Festgelegt; sachlich beschlossen):** Bewegungsbezogene Hinweise auf Nachrichten vernetzter Nutzer. Zweck: Entdeckung, nicht Bildschirmzeit; Konsequenz: Standort- und Notification-Funktion; offen sind Radius, Frequenz, Berechtigung und Hintergrundstrategie. G2 führt dies als ADR-008.

### ADR-008 – Standortbasierte Benachrichtigungen

- **Status:** Beschlossen. G2: Festgelegt.
- **Entscheidung:** Beim Bewegen können Hinweise auf örtlich relevante Pees vernetzter Nutzer ausgelöst werden.
- **Begründung:** Neugier und Begegnung in der realen Umgebung.
- **Konsequenzen:** Standort-/Geofencing-Mechanismus und Benachrichtigungslogik; Betriebssystemrestriktionen beachten.
- **Offene Fragen:** Hintergrund-Ortung, Radius, Häufigkeit, Filter, Berechtigungen, lokale/serverseitige Auslösung, Umgang mit deaktivierten Benachrichtigungen.
- **Änderungen:** Inhaltlich G1/ADR-007.
- **Historische Belegung G1 – „Ende-zu-Ende-Verschlüsselung“ (Vorgeschlagen; weiterhin nicht ausdrücklich beschlossen):** Datenschutz durch verschlüsselte Übertragung, Konsequenz: Identitäts- und Schlüsselmanagement; konkrete Verfahren, Authentisierung, Berechtigungen und Sicherheitsreview offen. G2 führt dies als ADR-009.

### ADR-009 – Ende-zu-Ende-Verschlüsselung

- **Status:** Vorgeschlagen. G2: Vorgeschlagen; keine ausdrückliche Freigabe eines E2EE-Protokolls.
- **Entscheidung:** Noch offen; Assistent schlug E2EE vor.
- **Begründung:** Schutz des Pee-Inhalts vor unbefugten Dritten, auch bei Vermittlung/Weiterleitung.
- **Konsequenzen:** Bei Annahme sichere Schlüsselverwaltung, Geräteidentität, Authentisierung und Prüfung von Berechtigungen; Transportverschlüsselung allein löst diese Fragen nicht.
- **Offene Fragen:** Kryptografie, Schlüsselverteilung/-rotation, Gerätewechsel, Mehrgerätebetrieb, lokale Verschlüsselung, Zugriffskontrolle.
- **Änderungen:** Sachlich G1/ADR-008; später E1 erweitert die Sicherheitsfragen, ohne sie zu entscheiden.
- **Historische Belegung G1 – „Übertragungs- und Verfügbarkeitsmodell“ (Offen; teilweise später beschlossen):** Ursprünglich Wahl zwischen striktem Autoren-P2P, verschlüsseltem Server-Zwischenspeicher und dezentralen Peers. G3/G4/G5 entscheiden Replikation, Peer-Abruf und passiven Abruf; Server-Inhaltsablage ausgeschlossen. Konkreter Internettransport und Verfügbarkeitsziele bleiben offen.

### ADR-010 – Nachrichtenübertragungsprotokoll

- **Status:** Offen. G2: Offen.
- **Entscheidung:** Kein Transportprotokoll abschließend freigegeben.
- **Begründung:** NAT-Traversal, mobile Erreichbarkeit, Datenschutz und plattformübergreifende Interoperabilität sind noch zu untersuchen.
- **Konsequenzen:** Ein Transport-PoC ist sinnvoll; fachliches Modell nicht an einen ungetesteten Transport koppeln (Empfehlung).
- **Offene Fragen:** WebRTC/libp2p/Alternativen, Signaling, STUN/TURN, Push, kryptografisches Protokoll, Retry/Timeout und Relay-Freigabe.
- **Änderungen:** E1 enthält einen WebRTC-Entwurf, ausdrücklich nicht beschlossen.
- **Historische Belegung G1 – „Mobile Entwicklungsplattform“ (Offen):** Wahl zwischen nativ und Cross-Platform. Vorteile/Abwägung abhängig von Anforderungen; G2 führt dies als ADR-011. K1 dokumentiert die spätere native Entwicklungsrichtung; kein belegter formeller Beschluss dieser historischen Nummer.

### ADR-011 – Mobile Entwicklungsplattform

- **Status:** Im ursprünglichen ADR-Register offen; ergänzender Projektkontext dokumentiert native Entwicklung als gewählte Arbeitsrichtung (K1). Keine ausdrückliche formelle ADR-Freigabe in diesem Planungsdialog.
- **Entscheidung:** Fachliche Baseline bindet an iOS/Android, nicht an ein Framework. K1: bewusst native und lokale Entwicklung mit SwiftUI/Xcode bzw. Kotlin/Android Studio, motiviert durch Plattformoptimierung und Unabhängigkeit. E1 setzt native Adapter als Entwurfsannahme voraus.
- **Begründung:** Performance/Plattformspezifika, Exit-Strategie nach Lovable-Erfahrung (K1); zuvor gemeinsame Codebasis nur Empfehlung des Assistenten.
- **Konsequenzen:** Native Implementierungen erfordern koordinierte fachliche Verträge, Tests und Interoperabilität; kein verbindlicher gemeinsamer Codekern.
- **Offene Fragen:** formale Bestätigung/Verankerung im ADR, Mindestversionen, gemeinsame Protokolle/Modelle, ggf. geteilter Kern.
- **Änderungen:** G1/ADR-010 war offen. K1: Xcode und Android Studio eingerichtet, GitHub/Copilot, iOS-Mockup in TestFlight; daraus keine Freigabe eines Backend- oder Transportstacks ableiten.
- **Historische Belegung G1 – „Backend-Technologie“ (Offen):** Backend-Verantwortung festgelegt, Sprache/Datenbank/Framework/Hosting nicht. G2 führt dies als ADR-012.

### ADR-012 – Backend-Technologie

**Nachtrag, 22. Dezember 2026:** ADR-035 – Backend-Technologie und Infrastrukturstrategie konkretisiert den nachfolgend festgehaltenen historischen Stand teilweise. Go, PostgreSQL/PostGIS, REST/JSON, OpenAPI und Docker Compose sind beschlossen; privates Synology-Netz für Entwicklung und netcup VPS für externe Tests sind vorgesehen. Produktives Hosting, P2P-Transport und weitere Sicherheits- und Betriebsdetails bleiben offen. Die ursprüngliche historische Belegung bleibt unverändert.

- **Status:** Offen. G2: Offen.
- **Entscheidung:** Kein konkreter Stack freigegeben.
- **Begründung:** Erst fachliche Anforderungen und Transport-/Sicherheitsbedürfnisse klären.
- **Konsequenzen:** Backend als Metadaten- und Gültigkeitsdienst; keine Bindung an Sprache, Datenbank oder Anbieter.
- **Offene Fragen:** Sprache, API, Datenbank/Geoindex, Hosting, Skalierung, Betrieb, Identity und Signaling.
- **Änderungen:** E1 schlägt netcup-VPS/Docker Compose für einen PoC vor, keine Produktions- oder Hostingentscheidung.
- **Historische Belegung G1 – „Identitäts- und Benutzermodell“ (Offen):** Username/Autor als Metadatum vorgegeben; eindeutige Nutzer-/Geräteidentität und Authentifizierung technisch nötig, aber genaue Gestaltung (Account, mehrere Geräte, Registrierung, Wiederherstellung, Schlüssel) offen. Keine später belegte Freigabe.

### ADR-013 – Dezentrale Replikation auf Endgeräten

- **Status:** Beschlossen. G3: Festgelegt; G4: Beschlossen.
- **Entscheidung:** Pees dürfen auf mehreren Teilnehmergeräten existieren und als Quelle dienen.
- **Begründung:** Ludwig: Nachricht auf vielen Geräten „lebt“, verbessert Verfügbarkeit.
- **Konsequenzen:** Dezentraler Inhaltsspeicher; Replikate müssen Widerruf und Gültigkeit beachten; keine persistente Serverkopie. Verfügbarkeit nicht garantiert.
- **Offene Fragen:** Aufbewahrung, lokale Speichergrenzen, Kopien bei Gerätewechsel, Quelle/Peer-Auswahl.
- **Änderungen:** ADR-029 beschränkt Replikation auf bewusste Interaktion.
- **Historische Belegung G2 – „Verfügbarkeitskonzept“ (Offen):** Wahl zwischen Autoren-P2P, Relay ohne Speicherung, Peer-Replikation und verschlüsseltem Cache. Replikation und ausschließlich Endgerätespeicher später beschlossen; Zustellgarantien, Erreichbarkeits-/Timeout-Ziele und Relay-Einzelheiten offen. Kein neuer Nummernersatz.

### ADR-014 – Nachrichtenabruf von anderen Peers

- **Status:** Beschlossen. G3: „Nachrichtenabruf auch von anderen Endgeräten“ (Festgelegt); G4: Beschlossen.
- **Entscheidung:** Ein berechtigtes Gerät kann eine Nachricht auch von einem anderen Gerät mit gültiger Kopie abrufen, wenn der Autor offline ist.
- **Begründung:** Mehr mögliche Quellen erhöhen potenzielle Verfügbarkeit; Inhalt bleibt auf Geräten.
- **Konsequenzen:** Quelle muss nicht Autor sein; Authentizität und Gültigkeit der Kopie sowie Abrufberechtigung sind zu prüfen.
- **Offene Fragen:** Peer-Auswahl, Berechtigung, Quellenwechsel, Authentisierung, Retry.
- **Änderungen:** Zentrales Peer-Verzeichnis (ADR-022) und ausschließlich passive Replikation (ADR-029) konkretisieren die Architektur.

### ADR-015 – Globaler Kill Switch

- **Status:** Beschlossen. G3: „Globaler Kill Switch für den Autor“ (Festgelegt); G4: Beschlossen.
- **Entscheidung:** Autor kann seinen Pee global widerrufen und damit die Löschung der Kopien durch regelkonforme Clients veranlassen.
- **Begründung:** Datenhoheit auch bei dezentraler Replikation.
- **Konsequenzen:** Backend setzt Widerruf, weitere Nutzung/Replikation wird bei Prüfung gesperrt; Geräte müssen bei Kenntnis löschen. Keine Garantie gegen Screenshots, exportierte Inhalte, manipulierte Clients oder Offline-Geräte ohne Ausführung.
- **Offene Fragen:** genaue Authentifizierung, Widerrufsablauf und Race Conditions, UX, Löschmonitor, Reichweite von Backups.
- **Änderungen:** G4 ergänzt Author KeepAlive und Zertifikate; G6 bestätigt Autorenkontrolle samt externer Grenzen.

### ADR-016 – Zentrale Gültigkeitsverwaltung

- **Status:** Beschlossen. G3: „Zentrale Gültigkeitsverwaltung mittels isAlive“ (Festgelegt); G4: Beschlossen.
- **Entscheidung:** Autorwiderruf verändert den zentralen Gültigkeitsstatus des Pee, beispielhaft `isAlive = false`; Clients gleichen diesen ab.
- **Begründung:** Einheitliche Gültigkeit trotz dezentraler Inhalte.
- **Konsequenzen:** Backend ist maßgebliche Widerrufsinstanz, nicht Inhaltsquelle; gültige lokale Kopien und weitere Abrufe sind zu kontrollieren.
- **Offene Fragen:** endgültiges Zustandsmodell, Revisions-/Konfliktregeln, Signatur, Fristen, Löschmarkierungen.
- **Änderungen:** G4 um autorabhängigen KeepAlive und Gültigkeitszertifikate erweitert. `isAlive` ist ausdrücklich gewünschtes Konzept, aber kein vollständig autorisiertes Datenbankschema.

### ADR-017 – Synchronisierte Löschung lokaler Kopien

- **Status:** Beschlossen. G3: „Löschung lokaler Kopien bei Serversynchronisierung“ (Festgelegt); G4: Beschlossen.
- **Entscheidung:** Geräte, die den Widerruf beim Serverabgleich erfahren, sollen ihre lokale Instanz löschen.
- **Begründung:** Durchsetzung des Autorenwillens auf Teilnehmergeräten.
- **Konsequenzen:** Bei Kenntnis nicht mehr anzeigen, weitergeben oder aktiv vorhalten. Offline-Geräte erfahren Widerruf erst später; Ablaufzertifikate ergänzen das Verfahren. Physische Löschung kann erst bei App-Ausführung erfolgen.
- **Offene Fragen:** Sync-Zeitpunkte, atomare lokale Löschung, Attachments und Backups, Umgang mit Wiederherstellung.
- **Änderungen:** Assistent empfiehlt Push (Beschleunigung), Statusabgleich bei App-Start/Wiederverbindung und Gültigkeitsprüfung vor Weitergabe; diese Implementierungsdetails wurden nicht einzeln freigegeben.

### ADR-018 – Tombstone Pattern

- **Status:** Empfohlen. G3/G4: Empfohlen.
- **Entscheidung:** Nicht beschlossen; Widerruf als Löschmarkierung im zentralen Verzeichnis behalten, statt Metadaten sofort vollständig zu entfernen.
- **Begründung:** Verspätet synchronisierende Geräte müssen eine Löschung erkennen und dürfen einen alten Pee nicht wiederbeleben.
- **Konsequenzen:** Bei Umsetzung Aufbewahrungsregeln, Abgleich und Schutz vor Wiederauferstehung erforderlich.
- **Offene Fragen:** Dauer/Minimalumfang des Tombstones, Abgleich mit abgelaufenen Zertifikaten, Datenschutz und Bereinigung.
- **Änderungen:** Keine spätere ausdrückliche Zustimmung nachweisbar.

### ADR-019 – Kryptografische Signatur der Nachrichten

- **Status:** Empfohlen. G3/G4: Empfohlen.
- **Entscheidung:** Nicht beschlossen; Autor signiert Pee, replizierende Geräte erhalten Signatur und Leser prüfen Authentizität.
- **Begründung:** Peers sollen Inhalte nicht unbemerkt manipulieren können.
- **Konsequenzen:** Bei Annahme Schlüsselverwaltung, signierbares kanonisches Format, Bindung an Autor, ID und Metadaten; Signatur ist kein Ersatz für Vertraulichkeit.
- **Offene Fragen:** Algorithmus, Schlüsselrotation, Signaturumfang und Versionsmodell.
- **Änderungen:** E1 übernimmt Signaturprüfung als Entwurfsannahme, nicht als Freigabe.

### ADR-020 – Zeitlich begrenzte Gültigkeitszertifikate

- **Status:** Beschlossen. G3: Offen; G4: Beschlossen.
- **Entscheidung:** Jede Kopie soll eine zeitlich begrenzte Gültigkeit haben; Ablauf bei fehlender Erneuerung begrenzt die Nutzung ohne dauerhafte Serververbindung.
- **Begründung:** Kill Switch allein erreicht Offline-Geräte nicht; Ludwig wünscht Selbstbeendigung bei ausbleibendem Autoren-KeepAlive.
- **Konsequenzen:** Ablauf lokal erkennen, Nutzung/Weitergabe verweigern und den beschlossenen Lebenszyklus umsetzen; ausgeschaltete/suspendierte Geräte löschen erst bei Ausführung. Ein abgelaufenes Zertifikat beweist keine tatsächliche Löschung.
- **Offene Fragen:** konkrete Dauer, Zertifikatsaussteller und Signatur, sichere Zeitbasis, Toleranzen, Offline-Erneuerung und Umgang mit lokal veraltetem Zertifikat bei zentral noch gültigem Pee.
- **Änderungen:** Ursprünglicher Vorschlag bezog sich auf serverseitige Statusbestätigung (G3); G4 bindet Lebensdauer zusätzlich an Autor. Zwei getrennte Fristen sind nur Vorschlag ADR-026.

### ADR-021 – Unwiderruflichkeit einer Löschung

- **Status:** Empfohlen. G3/G4: Empfohlen.
- **Entscheidung:** Nicht ausdrücklich beschlossen; Assistent empfiehlt, widerrufenen Pee nicht wieder zu aktivieren, sondern bei erneuter Veröffentlichung eine neue ID zu erzeugen.
- **Begründung:** Eindeutigkeit von Widerrufen, Schutz vor Wiederbelebung alter Replikate.
- **Konsequenzen:** Bei Annahme terminaler Widerruf und neue Identität für Neupublikation.
- **Offene Fragen:** Freigabe, Unterscheidung zwischen Ablauf eines lokalen Zertifikats und finalem Ablauf des Pee, Fehlerfälle.
- **Änderungen:** Keine ausdrückliche Zustimmung zur Unwiderruflichkeit; nicht mit beschlossener Kill-Switch-Funktion gleichsetzen.

### ADR-022 – Zentrales Peer-Verzeichnis

- **Status:** Beschlossen. G4: Beschlossen.
- **Entscheidung:** Backend weiß, welche Teilnehmergeräte welche Pees besitzen, ohne deren Inhalt zu kennen.
- **Begründung:** Ludwig bevorzugt zentrale Auffindung und möchte Rückmeldung zur Vollständigkeit des Kill Switch; Erkenntnis möglicher Leserrückschlüsse wurde ausdrücklich abgewogen.
- **Konsequenzen:** Peer-Zuordnung als bewusst akzeptierte Metadatenausnahme; Kopien sollen kontrollierbar sein; Verfügbarkeit und Löschfortschritt können anhand registrierter Geräte beurteilt werden. Das Verzeichnis allein beweist weder tatsächliche Erreichbarkeit noch Löschung.
- **Offene Fragen:** Datenmodell, Geräte- vs. Nutzerzuordnung, Registrierung, Umgang mit unbestätigten Kopien, Datenminimierung, Sichtbarkeit für Autor, Aufbewahrung.
- **Änderungen:** G6 bekräftigt, dass Backend weiß, wer welche Nachricht besitzt, aber keine Inhalte kennt.

### ADR-023 – Author KeepAlive

- **Status:** Beschlossen. G4: Beschlossen.
- **Entscheidung:** Bleibt Lebenszeichen des Autors für eine zu bestimmende Frist aus, endet die Gültigkeit seiner Pees automatisch; Erneuerung hält sie gültig.
- **Begründung:** Ludwig will neben manuellem Widerruf ein automatisches Ende bei Inaktivität des Autors.
- **Konsequenzen:** Lebenszyklus muss vom authentifizierten Autor bzw. dessen berechtigten Geräten abhängen, nicht von Weiterverbreitung durch andere Peers.
- **Offene Fragen:** Dauer X, globale oder Pee-bezogene Verlängerung, einmalige Verlängerung aller aktiven Pees, mehrere Geräte, Bedeutung von „gemeldet“, Ablauf/Erneuerung.
- **Änderungen:** G6 ausdrücklich bekräftigt. Automatisches Senden durch App bleibt vorgeschlagen (ADR-027).

### ADR-024 – Löschbestätigungen der Peers

- **Status:** Empfohlen in konkreter Umsetzung; G4: Empfohlen. Der Nutzerwunsch nach Rückmeldung über vollständige Löschung ist ausdrücklich formuliert (ADR-022).
- **Entscheidung:** Assistent empfiehlt Bestätigung tatsächlicher lokaler Löschung durch Peers an Backend. Kein final freigegebenes Protokoll.
- **Begründung:** Unterscheidung zwischen angefordertem Widerruf, abgelaufenem Zertifikat und bestätigter Löschung.
- **Konsequenzen:** Rückmeldungen ermöglichen Fortschrittsanzeige registrierter Kopien, jedoch nur Selbstauskunft regelkonformer Geräte.
- **Offene Fragen:** Signatur/Authentisierung und Inhalt der Bestätigung, unregistrierte Kopien, Fehler/Retry, Datenaufbewahrung.
- **Änderungen:** Keine zusätzliche ausdrückliche Umsetzungsgenehmigung.

### ADR-025 – Aggregierter Löschmonitor für den Autor

- **Status:** Empfohlen. G4: Empfohlen.
- **Entscheidung:** Vorschlag, Autoren aggregierte Zahl registrierter, gelöschter und ausstehender Kopien sowie maximale Restgültigkeit anzuzeigen, nicht Identitäten der Leser.
- **Begründung:** Nutzerwunsch nach Löschrückmeldung mit möglichst geringem Eingriff in Leserdatenschutz.
- **Konsequenzen:** Ein UI-Konzept mit Beispielzahlen wurde gezeigt, keine realen Metriken. „Alle registrierten Kopien bestätigt gelöscht“ ist keine globale Vernichtungsgarantie.
- **Offene Fragen:** genaue UI, Aggregationsgrenzen, Leserprivatsphäre, Missbrauchsschutz, Statusdarstellung.
- **Änderungen:** Kein konkretes UI beschlossen.

### ADR-026 – Zwei getrennte Gültigkeitsfristen

- **Status:** Vorgeschlagen. G4: Vorgeschlagen.
- **Entscheidung:** Noch nicht beschlossen; Assistent schlägt länger gültiges Author KeepAlive (z. B. 30 Tage) und kürzeres Replica Certificate (z. B. 24 Stunden) vor.
- **Begründung:** Autoren-Inaktivität und maximale Offline-Widerrufslatenz getrennt steuern.
- **Konsequenzen:** Bei Annahme darf Replica Certificate das Author KeepAlive nicht überdauern; keine Erneuerung nach Widerruf. Differenzierung von vorläufig gesperrtem Replikat und final beendetem Pee nötig.
- **Offene Fragen:** Freigabe des zweistufigen Modells, Fristen, Zustände, Umgang mit Netzunterbrechung und Uhrmanipulation.
- **Änderungen:** Die Beispiele sind unverbindlich, keine festgelegten Zeitwerte.

### ADR-027 – Automatische KeepAlive-Erneuerung

- **Status:** Vorgeschlagen. G4: Vorgeschlagen.
- **Entscheidung:** Assistent schlägt vor, die App könne automatisch Erneuerungen senden, sodass Autor nicht jeden Pee manuell verlängern muss.
- **Begründung:** Komfort ohne Aufgabe des Autorprinzips.
- **Konsequenzen:** Bei Annahme muss geklärt sein, welche bewusste Aktivität als fortbestehender Autorenwille gilt; mobile Hintergrundausführung nicht garantiert.
- **Offene Fragen:** Auslöser, Frequenz, UI, Benutzersteuerung, Umgang mit deaktivierter App, globale oder individuelle Verlängerung.
- **Änderungen:** Keine ausdrückliche Freigabe. Automatischer Widerruf bei Inaktivität ist hingegen beschlossen.

### ADR-028 – Konkrete Gültigkeitsfristen

- **Status:** Offen. G4: Offen.
- **Entscheidung:** Keine feste Dauer X beschlossen.
- **Begründung:** Trade-off zwischen Offline-Nutzbarkeit, Löschgeschwindigkeit und Autoren-Inaktivität.
- **Konsequenzen:** Fristen nicht aus UI-Beispielen ableiten oder fest im Produkt voraussetzen.
- **Offene Fragen:** konkrete Frist(en), Ablaufsemantik, Erneuerungszeitpunkt, Grace Period, mögliche Nutzerkonfiguration.
- **Änderungen:** 5 Minuten, 1 Stunde, 24 Stunden, 7 Tage, 30 Tage und 90 Tage wurden illustrativ diskutiert; keine davon freigegeben.

### ADR-029 – Passive Replikation

- **Status:** Beschlossen. G5: ausdrückliche Nutzerentscheidung „Ja, ich lege passive Replikation als Architektur Entscheidung fest.“
- **Entscheidung:** Pee-Inhalte werden nur bei bewusster Benutzerinteraktion abgerufen. Keine automatische Replikation ungelesener Inhalte. Nach erfolgreichem Abruf und Registrierung wird Gerät potenzieller Peer.
- **Begründung:** Entspricht ursprünglicher Content-on-demand-Idee, begrenzt Daten-/Speicherverbrauch und unterstützt organische Verbreitung.
- **Konsequenzen:** Discovery bleibt metadatenbasiert; keine aktive Hintergrundverteilung oder Inhalts-Prefetch. Verfügbarkeit wächst mit erreichbaren gültigen Kopien. Widerruf, Gültigkeit und Peer-Verzeichnis gelten für Replikate.
- **Offene Fragen:** genaue Interaktionsereignisse, lokale Aufbewahrung/Eviction, On-demand-Abruf-/Registrierungsprotokoll, Verfügbarkeits-UX.
- **Änderungen:** Festlegung gegenüber der zuvor diskutierten aktiven Replikation; aktive Variante nicht ausgewählt.

## 5. Weitere ADR-Bezüge

### ADR-030 / Product Principle 001 – Produktleitprinzip (historischer Verweis, keine formal freigegebene ADR-Nummer)

- **Originalbezeichnungen:** Im ergänzenden Projektkontext bzw. E1 wird „ADR-030 / Product Principle 001 (Produktleitprinzip)“ referenziert; im Produktgespräch wurde das Leitprinzip tatsächlich als „PP-001 – Real Life First“ oberhalb der ADRs bezeichnet.
- **Status:** Inhalt verbindlich beschlossen (McLuhan, echtes Leben und echte Kontakte); ADR-030 als formale Nummer nur vorgeschlagener/historischer Bezug. „Real Life First“ als Markenformulierung ausdrücklich abgelehnt.
- **Entscheidung:** siehe PP-001 in Abschnitt 2.1.
- **Begründung:** Das Medium selbst verändert Verhalten; Produktgestaltung soll das reale Erlebnis fördern.
- **Konsequenzen:** Alle nachgelagerten Entscheidungen daran messen; kein Anspruch auf nachträglich erfundene ADR-Freigabe.
- **Offene Fragen:** interne Benennung, Messgrößen und formale Referenzkonvention.
- **Änderungen:** Markenhaltung „Die Welt ist kein Feed“ ausdrücklich bevorzugt.

### ADR-XXX – Internetbasierter P2P-Transport für Placessenger

- **Status:** Entwurf / Proposed – nicht beschlossen (E1, 13.12.2026).
- **Originalnummer:** ADR-XXX; vorläufiger Platzhalter. Keine neue Nummer vergeben.
- **Entscheidungsvorschlag:** WebRTC Data Channels als bevorzugter Internettransport für PoC, endgültige Freigabe erst nach Tests auf realen Geräten. Native libwebrtc-Distributionen, zunächst webrtc-sdk/Specs (iOS) und webrtc-sdk/android (Android), stasel/WebRTC als iOS-Alternative; genaue Versionen, Lizenz, Prüfsummen, Sicherheit und Kompatibilität ungeklärt.
- **Begründung:** Etablierter Transport mit NAT-Traversal, native Adapter und interoperable Basis; Backend-Sprache unabhängig.
- **Konsequenzen (bei Annahme):** Native Binärabhängigkeiten, zusätzliche Signaling-/optionale Relay-Infrastruktur, mögliche Relay-Kosten und IP-Offenlegung, weiterhin keine garantierte Hintergrund-Erreichbarkeit.
- **Offene Fragen:** TURN-Freigabe inklusive flüchtiger Paketpufferung; SDK-Lieferkette, Identität/Kryptografie, Wire-Schemas, Push, Verfügbarkeitsziele, VPS-Ressourcen, Backend-Stack, Hostwechsel.
- **Änderungen:** Keine freigegebene Änderung nachweisbar. Der Entwurf ersetzt weder ADR-010 noch ADR-029.
- **Quelle:** vollständiger separater Entwurf: [ADR-Entwurf-P2P-Architektur.md](https://chatgpt.com/library?file_id=libfile_cf16f771d8b081919e2694210f92ae78&account_id=personal).

## 6. Vorgeschlagene Datenmodelle (kein finaler Schema-Beschluss)

### 6.1 Zentraler Pee-Metadatensatz

Historischer Vorschlag aus G3:

| Originalfeld | Vorgeschlagener Typ | Zweck |
|---|---|---|
| postId | UUID | Eindeutige Nachrichten-ID |
| authorId | UUID | Eindeutige Autoren-ID |
| username | String | Anzeigename bzw. Benutzername |
| latitude | Double | Breitengrad |
| longitude | Double | Längengrad |
| createdAt | Timestamp | Erstellungszeitpunkt |
| isAlive | Boolean | Gültigkeit/Widerruf |
| revokedAt | Timestamp / Null | Zeitpunkt des Widerrufs |
| revision | Integer | Version der Metadaten |

Der besprochene Begriff ist fachlich **Pee**. Die historischen Feldnamen `postId` / `PostReplica` sind nur Vorschläge des damaligen Gesprächs; eine Umbenennung in `peeId` oder verbindliche Swift-/Kotlin-/Wire-Typen wurde noch nicht beschlossen. Username/Anzeigename und eindeutige Nutzeridentität sind getrennt zu spezifizieren.

### 6.2 Zentraler Replikatdatensatz (PostReplica)

Historischer Vorschlag aus G4:

| Originalfeld | Zweck |
|---|---|
| postId | ID des Pee |
| peerId | Pseudonymisierte Geräte-ID |
| replicatedAt | Zeitpunkt der Replikation |
| lastSeenAt | Letzter Kontakt |
| certificateExpiresAt | Ablauf des lokalen Zertifikats |
| replicaStatus | Replikatstatus |
| deletedAt | Bestätigter Löschzeitpunkt |

Sämtliche Felder außer dem grundsätzlichen Bedarf an Peer-Zuordnung und Gültigkeits-/Widerrufsverwaltung sind Implementationsempfehlungen, kein freigegebenes Backend-Schema. Insbesondere `lastSeenAt` und Zeitpunkte sind auf Notwendigkeit und Datenschutz zu prüfen.

### 6.3 Gültigkeitszertifikat

G3 enthielt folgenden **illustrativen** Inhalt, keine verabschiedete Wire-Spezifikation:

```json
{
  "postId": "550e8400-e29b-41d4-a716-446655440000",
  "isAlive": true,
  "revision": 1,
  "validatedAt": "2026-12-11T10:00:00Z",
  "validUntil": "2026-12-12T10:00:00Z"
}
```

Kryptografische Backend-Signatur wurde empfohlen. Das spätere Autoren-KeepAlive erweitert das anfängliche Modell; das Beispiel bildet diese Abhängigkeit noch nicht ab. Weder Zertifikatsformat noch ausstellende Schlüssel oder Fristen sind festgelegt.

### 6.4 Empfohlene Replikatzustände

| Zustand | Bedeutung im ursprünglichen Vorschlag |
|---|---|
| ACTIVE | Kopie vorhanden und gültig |
| REVOCATION_PENDING | Löschung angefordert |
| DELETION_CONFIRMED | Gerät meldet Löschung |
| EXPIRED_UNCONFIRMED | Zertifikat abgelaufen, physische Löschung nicht bestätigt |

Weitere technisch diskutierte Zustände: ausstehende Replikation (Registrierung schon bei Abrufberechtigung, um Verbindungsabbrüche einzubeziehen), ungültige/teilweise Übertragung. Keine abschließende State Machine; insbesondere ist ein ausstehender Abruf kein Beweis einer vorhandenen Kopie.

## 7. Lebenszyklus und Interaktionsabläufe

### 7.1 Erstellen, entdecken, abrufen

Aus den beschlossenen Anforderungen ergibt sich der fachliche Ablauf:

1. Autor erstellt einen Pee an einem realen Ort. Inhalt lokal speichern; relevante Metadaten im Backend bekannt machen.
2. Andere Nutzer erhalten zunächst nur Discovery-Metadaten für relevante Orte; Bewegungs-/Vernetzungsregeln bestimmen Hinweise.
3. Bewusste Interaktion löst den Abruf aus.
4. Eine gültige Kopie wird bei erreichbarem Autor oder anderem Peer angefordert.
5. Regelkonformer Client speichert den erhaltenen Inhalt lokal und kann nach Registrierung als Peer dienen. Keine automatische Replikation ungelesener Inhalte.

**Empfohlene (nicht verbindlich beschlossene) Protokollkonkretisierung:** Backend prüft vor Abruf Status und Berechtigung, registriert ausstehende Replikation bei Autorisierung, liefert geeignete Quellen; Peer liefert Inhalt verschlüsselt; Leser prüft Signatur und Gültigkeit, bestätigt Registrierung, erhält bzw. validiert Zertifikat. Erst danach Anzeigen/Freigeben zur weiteren Replikation. Transferabbrüche/Teilübertragungen sind gesondert zu behandeln. Der ursprünglich gezeigte Sequenzentwurf sah Zertifikat nach Replikationsbestätigung vor; genaue Reihenfolge und Transaktionsgrenzen sind offen.

### 7.2 Autorwiderruf

1. Autor löst Kill Switch aus.
2. Zentraler Status wird widerrufen (konzeptionell `isAlive = false`).
3. Regelkonforme Geräte unterbinden nach Kenntnis Anzeige, Weitergabe und weitere Replikation und löschen lokale Instanzen.
4. Geräte ohne Verbindung erhalten die Information beim nächsten erfolgreichen Abgleich; abgelaufene Zertifikate begrenzen unabhängig davon die Nutzung.
5. Peer-Verzeichnis ermöglicht Rückmeldungen über bekannte Replikate. Die konkrete Bestätigung (ADR-024) und aggregierte Darstellung (ADR-025) sind Empfehlungen.

**Empfohlene Mechanismen:** Best-effort-Push als Ausführungsanstoß, Abgleich beim App-Start und bei Wiederherstellung der Verbindung, erneute Gültigkeitsprüfung vor Replikation. Keine Push-Zustellgarantie. Löschmarkierung (ADR-018) und terminaler Widerruf (ADR-021) empfohlen.

### 7.3 Ablauf durch Autoren-Inaktivität

- Autor bestätigt per KeepAlive die weitere Gültigkeit; ohne Erneuerung innerhalb der noch offenen Frist X endet die Gültigkeit des Pee.
- Zertifikate ermöglichen lokalen Ablauf auch ohne zeitgleiche Backendverbindung. Ausgeschaltete Geräte können erst bei späterer Ausführung löschen; keine Hintergrundausführung garantiert.
- Ein abgelaufenes lokales Zertifikat kann in einem zweistufigen Modell auch dann auftreten, wenn der Pee beim Backend noch gültig ist. Ob eine solche Kopie zu löschen oder bis zur erneuten Prüfung zu sperren ist, muss festgelegt werden; der finale Ablauf des autorabhängigen Pee führt dagegen zur Beendigung seines Lebenszyklus. Das ursprüngliche einstufige Modell ging von Löschung bei Ablauf aus.
- Vorgeschlagene getrennte Author-/Replica-Fristen dürfen nicht als bereits beschlossen umgesetzt werden.
- Ein Reader darf durch seinen eigenen Kontakt die autorabhängige Lebensdauer nicht unabhängig vom Autor verlängern.

### 7.4 Löschmonitor als UX-Entwurf

Der Assistent illustrierte 21 von 24 bestätigten Löschungen (87,5 %), zwei ausstehende und eine abgelaufene, unbestätigte Kopie sowie maximale Restgültigkeit von 18 Std. 42 Min. Dies sind fiktive UI-Beispieldaten, keine Messwerte oder SLAs. „Bestätigt gelöscht“, „ausstehend“ und „abgelaufen, unbestätigt“ müssen unterscheidbar bleiben. Aggregation statt persönlicher Leserhistorie ist empfohlen, nicht abschließend freigegeben.

## 8. Technische Rahmenbedingungen und Datenschutz

### 8.1 Mobile Erreichbarkeit

- iOS und Android lassen keine uneingeschränkte dauerhafte Ausführung mobiler Apps im Hintergrund erwarten. Ein eingeschaltetes Gerät ist nicht automatisch ein erreichbarer Peer.
- Hintergrund-Push-Nachrichten sind Best effort und können verzögert werden oder keine App-Ausführung bewirken.
- Replikation erhöht die Anzahl potenzieller Quellen, garantiert aber keine sofortige Verfügbarkeit; mindestens ein tatsächlich erreichbares Gerät mit gültiger Kopie erforderlich.
- Ein neuer und noch nie abgerufener Pee hängt zunächst von der Verfügbarkeit des Autoren-Geräts ab.
- Die UI muss zwischen vorübergehender Nichtverfügbarkeit und Widerruf/Ablauf unterscheiden (Empfehlung).
- Keine Behauptung, dass ein ausgeschaltetes Gerät Inhalte aktiv löscht, oder dass der Autor den physischen Zustand fremder Geräte kontrolliert.

### 8.2 Datenhoheit und Sicherheitsgrenzen

Beschlossene Datenhoheit gilt innerhalb regelkonformer Placessenger-Clients. Screenshots, manuell exportierte Daten, manipulierte Clients oder externe/alte Sicherungen lassen sich nicht sicher kontrollieren. Löschbestätigungen sind Client-Aussagen, kein unabhängiger Nachweis physischer Vernichtung aller Kopien.

Username, Ort, Zeitstempel und Peer-Zuordnung können Aufenthalts-/Beziehungsinformationen offenlegen; Metadaten sind nicht automatisch anonym. Ausdrücklich akzeptiert ist die Peer-Zuordnung wegen Auffindung und Löschkontrolle, nicht die Einführung eines zentralen Bewegungs- oder Lesertrackings als Produktfunktion.

Weitere **empfohlene** Schutzmaßnahmen, nicht im Einzelnen beschlossen:

- Keine permanente serverseitige Speicherung aktueller Nutzerposition/Bewegungsverläufe.
- Möglichst lokale Auswertung von Standortinformationen und Schutz vor massenhaftem Abfragen.
- Verschlüsselte lokale Datenbank und private Schlüssel auf Endgeräten; E2EE als Architekturvorschlag (ADR-009).
- Öffentliche Schlüssel, Geräteidentität und Push-Tokens nur bedarfsgerecht; keine privaten Schlüssel auf dem Backend.
- Möglichst keine Werbe- oder Tracking-SDKs; minimale Metadatenaufbewahrung.
- Nur aggregierte Löschinformationen für Autoren; keine automatische Offenlegung einzelner Leser und Lesezeitpunkte.
- Berechtigungsprüfung, Authentisierung, Replay-Schutz, Zugriff auf Metadaten, Missbrauchsschutz, Wiederherstellung/Backups und Schlüsselwechsel müssen fachlich und technisch spezifiziert werden.

### 8.3 Historisch diskutierte Alternativen

| Modell | Inhalt auf Server | Ergebnis |
|---|---|---|
| Ausschließlich Autoren-P2P | Nein | Durch beschlossene Peer-Replikation nicht mehr alleiniges Modell |
| P2P mit Relay als Live-Weiterleitung | Keine persistente Ablage | Diskutiert, Freigabe flüchtiger Relay-Pufferung offen |
| Dezentrale Replikation bei anderen Endgeräten | Nein | Beschlossen, ausschließlich passiv |
| Verschlüsselter Server-Zwischenspeicher / Store-and-forward | Ja | Widerspricht ausdrücklich beschlossener Endgerätespeicherung; nicht Teil der Zielarchitektur |
| Dezentrale Peer-Suche statt zentralem Verzeichnis | Nein | Zugunsten eines zentralen Peer-Verzeichnisses nicht ausgewählt |
| Aktive Replikation ohne bewussten Abruf | Nein | Nicht ausgewählt; ADR-029 entscheidet passive Replikation |

## 9. Ergänzender P2P-Entwurf (E1) – technische Konkretisierung nur zur Prüfung

Alle Angaben in diesem Abschnitt sind Vorschläge des Entwurfs vom 13.12.2026, keine freigegebenen Produktionsanforderungen.

### 9.1 Transport, Sicherheit, Infrastruktur

- WebRTC Data Channels, keine Audio-/Videotracks, keine dafür erforderlichen Mikrofon-/Kameraberechtigungen. Direkte ICE-Verbindungen bevorzugen; STUN und optional coturn/TURN als verschlüsseltes Live-Relay ohne persistente Inhaltsablage oder Store-and-forward. Flüchtige Paketpufferung bedarf ausdrücklicher Freigabe, andernfalls direkte Versuche mit akzeptierten Fehlschlägen.
- Authentifiziertes HTTPS/WSS-Signaling, kurzlebige Sitzungen, Offer/Answer und ICE-Kandidaten, keine Pee-Inhalte. Push nur mit undurchsichtiger kurzlebiger Anfrage-ID (APNs/FCM Best effort), keine missbräuchlichen VoIP-Pushes. Begrenzte Peer-Anfragen, Backoff, Ablauffrist.
- Transport hinter Schnittstelle kapseln, fachliches Protokoll/Speicher unabhängig halten; Swift-/Kotlin-Adapter, gemeinsame Rust-Engine nur bei nachgewiesenem Bedarf prüfen.
- DTLS schützt Transport auch über TURN, ersetzt keine Geräte-/Autorenidentität; Fingerprints an authentifizierte Sitzung binden. Signaturen, Schlüsselrotation, sichere Schlüsselablage, Autorisierung, Replay-Schutz getrennt entwerfen und reviewen; keine eigenen Kryptoprimitiven.
- Geordneter zuverlässiger Data Channel, begrenzte Chunks, Backpressure, Größen-/Hash-/Autorensignatur-/Metadaten-/Zertifikatsprüfung; bekannten Widerruf vor Annahme prüfen, Teilübertragungen nicht anbieten. Nach erfolgreicher Validierung speichern, Verzeichnis aktualisieren. Bei keinem Peer temporären Fehler und erneuten Versuch ermöglichen.
- P2P kann IP-Adressen zwischen Peers offenlegen. Relay-only-Modus als Option prüfen. Keine Inhalte, Tokens oder vollständigen SDP/ICE-Daten in Logs; minimale Verbindungsmetadaten, kurzlebige TURN-Zugangsdaten, Quoten und Missbrauchsschutz.
- PoC auf vorhandenem netcup-VPS, sofern Ressourcen/Netz ausreichen; Docker Compose, HTTPS-Signaling, separater coturn-Container. TURN erfordert öffentliche UDP/TCP/TLS-Erreichbarkeit sowie Relay-Portbereich: IPv4/IPv6, Firewall, Zertifikate, Portkonflikte und Bandbreite prüfen. Signaling-Zustand zunächst kurzlebig/lokal, bei horizontaler Skalierung auslagern/routen. API, Signaling, TURN später getrennt skalieren; Hostingwechsel möglich, nicht automatisch.
- Alternativen aus E1: swift-libp2p/jvm-libp2p (mobile Reife/NAT-Traversal prüfen), rust-libp2p + UniFFI (FFI-/Build-/Lifecycle-Aufwand), Nearby Connections/Wi-Fi Aware (separate spätere Erweiterung), eigener QUIC-Transport (kein derzeit ausreichender Vorteil), serverseitiges Store-and-forward (nicht vereinbar).

### 9.2 Vorgeschlagene PoC-Kriterien aus E1

P2P Lab getrennt vom UI-Prototyp; zwei reale iPhones, danach Android und drittes Gerät; Suspendierung ohne Debugger testen. Je Kern-Netzwerkszenario mindestens 30 Versuche als erste Stichprobe; Ergebnisse nach Geräte-/OS-/Netzwerkzustand, keine produktiven Nutzerdaten. Vorläufige Zielwerte, keine SLA und keine gemessenen Zusagen.

| Test | Vorgeschlagenes Kriterium |
|---|---|
| Beide Apps aktiv; gleiches WLAN, verschiedene WLANs, WLAN/Mobilfunk, Mobilfunk/Mobilfunk | Je mindestens 29/30 erfolgreiche Abrufe mit zugelassenem TURN-Fallback; Direktquote separat |
| Erzwungener TURN-Fallback (falls freigegeben) | 29/30, Payload-Integrität |
| Aktiver Peer, Text bis 16 KiB | p95 bis validiertem Inhalt höchstens 5 s; Fehlschläge separat |
| 1 MiB und 5 MiB Testdateien | Integrität, Backpressure, Abbruch, Speicherverbrauch, Dauer messen |
| Hintergrund, gesperrt, Stromsparmodus, force quit | Zustell-/Aufweck-/Transferquoten getrennt ermitteln |
| Kein Peer erreichbar | Wartezustand spätestens nach vorgeschlagenen 15 s beenden; verspätete Sitzung sicher verwerfen |
| Dritter Peer, Autor offline | Gelesene gültige Kopie abrufbar, ungelesener Pee nicht repliziert |
| Manipulierter Inhalt, ungültige Sitzung, Ablauf/Widerruf | Kein akzeptierter ungültiger Inhalt in Negativtests |
| iOS ↔ Android | Vor plattformübergreifender Freigabe dieselben Kernfälle bestehen |

Weitere Messgrößen: ICE-Typ, Zeit bis Data Channel und bis validiertem Inhalt, Push-Latenz, Retry-Quote, Relay-Bytes, Akku/RAM. Hintergrundquoten sind zunächst Untersuchungsdaten; Produktakzeptanzschwelle später beschließen. Bei ungenügender Verfügbarkeit Architektur und UX neu bewerten, ADR-029 nicht stillschweigend aufheben. PoC ist kein Sicherheits- oder Produktionsnachweis.

E1 nennt Quellen zu WebRTC, RFC 8831, libp2p, UniFFI, Apple Background Tasks/Push, Google FCM und coturn. Diese sind im separaten Entwurf verzeichnet. Dieser Baseline-Abgleich hat keine neue externe Recherche und keine technische Messung durchgeführt.

## 10. Offene fachliche Entscheidungen (außerhalb bereits festgelegter ADRs)

| Bereich | Offene Entscheidung |
|---|---|
| Discovery und Geodaten | Wie nah muss Leser/Autor am Ort sein? Discovery-Radius/-Genauigkeit, Standortspoofing, Karten-/Listenansicht, Geoabfragen und Metadatenbudget. Erstellungs-Fixgrenzen siehe ADR-033. |
| Sichtbarkeit und Zugriff | Öffentlich, Freunde, individuell? Wer darf Metadaten sehen und Inhalte abrufen? Bereits lokal vorhandene gültige Kopien dürfen gemäß ADR-032 ortsunabhängig gelesen werden. |
| Lebensdauer und Identität | Standard-Lebensdauer, individuelle Fristen, KeepAlive-Auslöser, Mehrgerätebetrieb, Gerätewechsel, Verlust und Accountlöschung |
| Inhaltstypen | ADR-032 legt Text als ersten Schritt sowie Bild, Audio und Video als spätere Inhaltstypen fest; Formate, Anhänge und Limits bleiben offen |
| Reaktionen und Antworten | Likes/Emojis/Antworten, eigene Pees oder untergeordnete Entitäten, Ortspflicht von Antworten/Kommentaren, Replikation und Widerruf dieser Inhalte |
| Social Graph | Folgen vs. gegenseitige Freundschaft, Kontakte/Gruppen, Blockieren |
| Replikation | Aufbewahrung, Bookmark, lokaler Speicherverbrauch, Eviction, Nutzerkontrolle, Peer-Auswahl und Löschbestätigung |
| Sicherheit | Kryptografische Architektur, Identität, Authentifizierung, Schlüssel, Metadatenzugriff, Standortnachweis, Missbrauchsschutz |
| Datenschutz und Moderation | Schutz vor Bewegungsprofilen, Meldung rechtswidriger/missbräuchlicher Inhalte ohne regulären Server-Inhaltsspeicher, Aufbewahrung und Betroffenenrechte |
| Benachrichtigung | Frequenz, Trigger, Filter sowie Standort-/Push-Berechtigungen, UX unter Hintergrundrestriktionen |
| Technologie | Nicht durch ADR-035 konkretisierte Backend-, API- und Infrastrukturdetails, P2P-Transport/Relay, Tests und Plattform-Mindestversionen |
| Produktumfang und Geschäftsmodell | MVP-Abgrenzung, Priorisierung, Monetarisierung und Erfolgsmessung im Einklang mit PP-001 |
| Design/Marke | Finales Icon, reduzierte Varianten, Designsystem, endgültiger Manifest-Wortlaut, englische Sprachfassung |

### 10.1 Entwicklungsstand aus ergänzendem Projektkontext

K1 ist ein historischer Projektkontext zu lokaler nativer Entwicklung mit Xcode/SwiftUI und Android Studio/Kotlin, GitHub Copilot Agent, Repository in GitHub sowie einem iOS-UI-Mockup in TestFlight. Das Domain Model gemäß ADR-032 und die vorläufige Standortfix-Policy gemäß ADR-033 sind implementiert und lokal getestet. Core-Location-Integration, Backendfunktionen und P2P-Verbindungen sind nicht implementiert oder validiert; die Standortgrenzwerte müssen noch auf realen Geräten geprüft werden. Der Persistenzstatus wurde nachträglich durch ADR-034 konkretisiert (siehe Abschnitt 11.1).

## 11. Implementierungsleitplanken und Umgang mit diesem Dokument

Für Coding-Agenten und weitere Planung:

1. Beschlossene Anforderungen und PP-001 sind verbindlich, solange Ludwig sie nicht ausdrücklich ändert.
2. Keine automatische Inhaltsreplikation, kein heimlicher Server-Inhaltsspeicher, keine Verkürzung der Autorenkontrolle durch technische Vereinfachung.
3. Vorschläge (auch Datenfeldnamen, Status-Enums, Verfahren, Bibliotheken, Fristen, UI und PoC-Grenzwerte) nicht eigenmächtig in festgeschriebene Architekturentscheidungen umwandeln.
4. Vor Implementierung eines offenen Architekturthemas die konkrete Entscheidung dokumentieren und freigeben lassen; experimentelle PoCs als solche kennzeichnen.
5. Historische ADR-Nummernkollisionen sichtbar halten. Keine Nummern umwidmen; neue ADR-Nummern erst nach explizitem Registerabgleich vergeben. Zu Statuswechseln Datum, Entscheidungsträger, Grund, Konsequenzen und betroffene ADRs festhalten.
6. Das freigegebene Pee Domain Model ist in ADR-032 beschrieben; vorläufige Erstellungs-Fixgrenzen stehen in ADR-033. Plattformübergreifendes Serialisierungsformat, konkrete Discovery-Projektion, serverseitiger Gültigkeitszustand und Transportnachrichten bleiben davon getrennte offene Spezifikationen.
7. Keine absolute Lösch-, Sicherheits- oder Verfügbarkeitsgarantie für fremde Geräte behaupten.
8. Neue Produktentscheidungen anhand der Frage prüfen: Unterstützt sie das reale Leben und echte Kontakte, statt das Telefon selbst zum Erlebnis zu machen?

### 11.1 Nachtrag – lokale iOS-Persistenz (ADR-034, Accepted)

ADR-034 konkretisiert die zuvor offenen Punkte zu lokaler Persistenz und OS-/Cloud-Backups für iOS: SwiftData wird ohne CloudKit hinter einer Repository-Schnittstelle verwendet; sensible eigene und bewusst abgerufene fremde Pee-Daten werden vom regulären Backup ausgeschlossen. Das Backup-Attribut ist keine Verschlüsselung. Gerätegebundene Verschlüsselung ist Voraussetzung vor produktiver Nutzung und bleibt technisch offen. Die derzeitige Implementierung ist lokal testbar, aber noch nicht mit dem simulierten Veröffentlichungsablauf verbunden; reale iOS-Geräte- und Backup-Validierung steht aus. Frühere Aussagen in diesem historisch gewachsenen Dokument, die Persistenz und Backup als offen bezeichnen, sind für die in ADR-034 ausdrücklich geregelten iOS-Entscheidungen entsprechend nachträglich konkretisiert; weitere Plattform- und Schemafragen bleiben offen.

**Ende der konsolidierten Baseline.**
