# GitHub Copilot – Projektanweisungen für Placessenger

## Verbindliche Projektgrundlage

- Lies vor jeder Entwicklungsaufgabe `AGENTS.md`, `docs/PROJECT_STATUS.md` und `docs/PRODUCT_VISION.md`. Prüfe außerdem `docs/ARCHITECTURE_BASELINE.md`, `docs/PLACESSENGER_ARCHITECTURE_BASELINE.md`, relevante Architektur- und Sicherheitsdokumentation, `docs/OPEN_DECISIONS.md`, den ADR-Index und aufgabenrelevante akzeptierte ADRs.
- Die zuletzt vom Projektinhaber freigegebene Architekturdokumentation ist verbindliche Grundlage. Bekannte Widersprüche zwischen Baselines und historische ADR-Zuordnungen nicht eigenmächtig auflösen.
- Unterscheide ausdrücklich zwischen beschlossenen Entscheidungen, Empfehlungen, Vorschlägen, offenen Fragen, Implementierung, Simulation und nur berichteten Eigenschaften. Entwürfe, Beispiele und Testwerte sind keine freigegebenen Anforderungen.
- Falls die Dokumentation fehlt, widersprüchlich oder unklar ist, weise darauf hin und kläre die betroffene Entscheidung mit dem Projektinhaber, bevor du sie implementierst.
- Ändere beschlossene Architekturentscheidungen nicht eigenmächtig. Neue Architekturentscheidungen und Änderungen bestehender Entscheidungen müssen vor ihrer Umsetzung abgestimmt und nach Freigabe als ADR dokumentiert werden.
- Beachte historische ADR-Nummernkollisionen. Referenziere betroffene ADRs mit Nummer und Titel; vergib neue Nummern erst nach Abgleich mit dem ADR-Register.

## Produkt- und Architekturprinzipien

- Placessenger verbindet Menschen mit realen Orten und miteinander. Das Smartphone dient als Werkzeug für das reale Erlebnis. Berücksichtige PP-001 bei fachlichen und technischen Entscheidungen.
- Verwende die Fachbegriffe Pee (Singular) und Pees (Plural).
- Halte die zentrale Discovery-, Verzeichnis- und Gültigkeitsebene von der dezentralen Inhaltsebene getrennt.
- Speichere Pee-Inhalte ausschließlich auf Teilnehmergeräten. Implementiere keine zentrale Inhaltsdatenbank, auch nicht verschlüsselt oder temporär.
- Rufe fremde Pee-Inhalte ausschließlich bei bewusster Benutzerinteraktion ab (passive Replikation gemäß ADR-029). Kein automatischer Inhalts-Prefetch und keine aktive Hintergrundverteilung.
- Lokale iOS-Persistenz folgt ADR-034: SwiftData hinter einer Domain-unabhängigen Repository-Schnittstelle, CloudKit deaktiviert und sensible Pee-Daten vom regulären Backup ausgeschlossen. Backup-Ausschluss ist keine Verschlüsselung; gerätegebundene Verschlüsselung bleibt Voraussetzung vor produktiver Nutzung.
- Berücksichtige autorabhängige Gültigkeit, Widerruf (Kill Switch), lokale Löschung und das zentrale Peer-Verzeichnis gemäß den beschlossenen Grundlagen. Leser dürfen die Gültigkeit eines Pee nicht unabhängig vom Autor verlängern.
- Erhebe keine zusätzlichen personenbezogenen Metadaten ohne fachlich begründeten Bedarf und abgestimmte Entscheidung.
- Behaupte keine garantierte Hintergrund-Erreichbarkeit, sofortige globale Löschung oder Kontrolle über externe Kopien.
- Behandle insbesondere Transportprotokoll, Relay-Nutzung, Backend-Technologie, endgültige Datenmodelle, Kryptografie und konkrete Gültigkeitsfristen entsprechend ihrem dokumentierten Entscheidungsstatus. Übernimm keine offenen Vorschläge als Produktivanforderungen.

## Entwicklung

- Placessenger ist ein Monorepo; Zuständigkeiten und Entwicklungsabläufe stehen in `docs/REPOSITORY_STRUCTURE.md`, `docs/DEVELOPMENT.md` und ADR-031. VS Code mit Copilot ist die zentrale Agentenumgebung.
- Berücksichtige die beschlossene native Entwicklungsrichtung: Swift/SwiftUI und Xcode für iOS sowie Kotlin und Android Studio für Android. Orientiere dich an der tatsächlich vorhandenen Projektstruktur und den freigegebenen Spezifikationen.
- Bewahre die gemeinsame fachliche Semantik und die plattformübergreifende Interoperabilität.
- Prüfe vorhandenen Code und vorhandene Dokumentation, bevor du Änderungen vornimmst. Melde Widersprüche zur freigegebenen Architektur und schlage eine Lösung vor, bevor du den betreffenden Code oder die Dokumentation änderst.
- Beschränke Änderungen auf den vereinbarten Aufgabenbereich. Vermeide unnötige Abhängigkeiten, große Refactorings und nicht beauftragte Funktionen.
- Kennzeichne Experimente, Mockups und Proofs of Concept als solche. Stelle sie nicht als produktionsreife oder freigegebene Implementierung dar.
- Beachte die Versionsregeln in `docs/DEVELOPMENT.md`: Schlage bei Abschluss eines Entwicklungsmeilensteins eine fachliche Version vor und warte auf Freigabe. Erhöhe Versionsnummern nicht eigenmächtig; Xcode-Cloud-Buildnummern sind davon getrennt.
- Ergänze geeignete Tests für das geänderte Verhalten. Führe verfügbare Builds und Tests aus und berichte transparent über Ergebnisse, Fehler und nicht durchgeführte Prüfungen.
- Aktualisiere nach jedem abgeschlossenen Meilenstein und jeder statusändernden Rückmeldung die Roadmap gemäß „Roadmap nach einem Meilenstein mitpflegen“ in `AGENTS.md`, ohne dass der Nutzer daran erinnern muss. Pflege `docs/roadmap.json` und den Projektstatus, erzeuge Grafik und Übersichten mit `python3 scripts/update_roadmap.py` und prüfe sie mit `--check`. Verwende für öffentliche Texte die persönliche, einfache Sprache des Einzelentwicklers mit KI-Hilfe; erfinde keine Teams und keine nicht ausgeführten Prüfungen.
- Xcode-Projektdateien und Deployment-Konfiguration sind besonders geschützt: Dateiformat erhalten, unnötige Änderungen vermeiden und nach jeder beauftragten Projektkonfigurationsänderung unmittelbar `xcodebuild -list` sowie die betroffene Konfiguration validieren. Benutzeränderungen, Signing, Bundle-ID, Provisioning, Xcode Cloud, App-Icons, Gerätefamilien, Versionen und Export Compliance nicht ohne Auftrag verändern.
- Lege keine Zugangsdaten, privaten Schlüssel oder Tokens im Repository ab.
- Beachte ADR-036: Für eigenen Projektcode ist `AGPL-3.0-only` beschlossen; Rechte und Lizenzen Dritter bleiben erhalten. Prüfe neue Abhängigkeiten vor Aufnahme auf Herkunft und Lizenzkompatibilität, informiere über lizenzrelevante Änderungen und hole für Lizenzänderungen oder Ausnahmen die Freigabe des Projektinhabers ein.
- Versioniere keine personenbezogenen Testdaten oder privaten Infrastrukturinformationen; Konfigurationsbeispiele verwenden Platzhalter. Behandle Sicherheitslücken vertraulich und verantwortungsvoll statt sie unnötig öffentlich offenzulegen.
- Beachte ADR-037 bis ADR-043 als Accepted-Fachgrundlagen; konkreter Transport, Store-Konfiguration, Datenfelder, Gültigkeitsverfahren und UX-Details bleiben Open oder Proposed. Keine Produktimplementierung aus der Dokumentation allein ableiten.
- Bei neuer oder wesentlich geänderter Kryptografie, Schlüsselverwaltung, Netzwerkverschlüsselung, Signaturen, Authentifizierungsprotokollen oder Kryptografie-Abhängigkeiten einschließlich transitiver und P2P-Bibliotheken Apple Export Compliance prüfen und den Projektinhaber bei möglicher Bewertungsänderung aktiv informieren. Der Hinweis umfasst Funktion, Bibliotheksversion, Algorithmen/Zweck, betroffene Plattformen/Release, bisherige Deklaration, Fragebogenempfehlung, nötige Info.plist-Änderungen, Nachweise, Apple-Quellen und Unsicherheiten; siehe `docs/SECURITY.md`.
- Bei möglicherweise veränderter Compliance vor TestFlight-Upload oder Veröffentlichung die Bestätigung des Projektinhabers einholen. Keine eigenmächtige Deklaration oder Änderung von Info.plist-Werten; die letzte bestätigte Bewertung mit geprüftem Commit beziehungsweise Build in `docs/SECURITY.md` dokumentieren.
- Git-Commits folgen `type(scope): concise description` auf Englisch. Wesentliche Implementierungen erhalten einen aussagekräftigen Body mit Motivation, Änderungen, Auswirkungen, relevanten ADRs, tatsächlichen und ausstehenden Prüfungen, Einschränkungen und gegebenenfalls Migrations-/Deployment-Schritten; kleine eindeutige Änderungen dürfen nur eine Überschrift haben. Keine generischen Beschreibungen, unbelegten Behauptungen oder unnötigen Dateilisten; Autorenschaft und Co-Author-Metadaten erhalten. Details und Beispiele stehen in `docs/DEVELOPMENT.md`.
- Veröffentlichte Historie nicht umschreiben, kein Force-Push oder eigenmächtiges Rebase. Bei erforderlicher Abnahme vorher kein Commit oder Merge; danach nur ausdrücklich beauftragte Schritte ausführen und überprüfen.

## Sprache und Kommunikation

- Antworte und dokumentiere fachliche Entscheidungen, ADRs und Umsetzungsvorschläge auf Deutsch.
- Passe den Stil an die Zielgruppe an: Öffentliche Texte wie README und Roadmap sind persönlich, natürlich und auch ohne technische Vorkenntnisse verständlich; die Ich-Perspektive des Entwicklers ist erlaubt. Placessenger ist ein persönliches Projekt eines einzelnen Entwicklers mit KI-Unterstützung. Keine erfundenen Teams, Biografien oder Erfolge und keine unnötige Unternehmenssprache oder generischen KI-Marketingformulierungen.
- Technische Dokumentation bleibt eindeutig und präzise. Fachliche Entscheidungen, Sicherheitsanforderungen, historische Nachweise und Status wie `Accepted`, `Proposed` und `Open` bei sprachlichen Änderungen unverändert erhalten.
- Verwende englische Bezeichner im Quellcode, englische Code-Kommentare und englische Commit-Nachrichten.
- Halte Benutzeroberflächentexte für die spätere Lokalisierung vom fachlichen Code getrennt; berücksichtige dabei den bestehenden Projektstand.
- Nenne bei relevanten Änderungen die betroffenen ADRs, Annahmen, offenen Fragen und Auswirkungen. Mache kenntlich, wenn etwas nicht überprüft werden konnte.
- Wenn der Projektinhaber ausschließlich eine Analyse oder einen Abgleich ohne Codeänderungen beauftragt, ändere keine Projektdateien.
- Ein Entwicklungsauftrag ist nicht allein durch Implementierung und Tests abgeschlossen. Berichte ausdrücklich Branch, Implementierungs-, Test-, Commit-, Merge- und Push-Status, Sauberkeit des Arbeitsbaums und gegebenenfalls ausstehende Abnahme. Vor dem nächsten Auftrag muss der Ausgangsstand gesichert und nachvollziehbar sein.

Vollständige übergreifende Regeln stehen in `AGENTS.md`; pfadspezifische Regeln stehen in `.github/instructions/`.
