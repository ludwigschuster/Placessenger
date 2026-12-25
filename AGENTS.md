# Arbeitsregeln für Entwicklungsagenten

Diese Datei gilt für GitHub Copilot, Codex, Claude Code und andere Agenten. Sie ergänzt die maßgeblichen Produkt- und Architekturquellen; sie autorisiert keine Implementierung außerhalb eines konkreten Auftrags.

## Vor jeder Entwicklungsaufgabe

1. Lies `AGENTS.md`, `docs/PROJECT_STATUS.md` und `docs/PRODUCT_VISION.md`.
2. Lies die relevanten Abschnitte aus `docs/ARCHITECTURE_BASELINE.md`, `docs/ARCHITECTURE.md`, `docs/SECURITY.md` und `docs/OPEN_DECISIONS.md`.
3. Prüfe den ADR-Index in `docs/adr/README.md` und die aufgabenrelevanten akzeptierten ADRs.
4. Ermittle Git-Root und `git status`; identifiziere und bewahre sämtliche Benutzeränderungen.
5. Trenne implementierte, simulierte, geplante und berichtete, aber nicht verifizierte Eigenschaften. Erfinde keine Anforderungen.
6. Erkenne Konflikte mit akzeptierten Entscheidungen und frage vor einer Änderung nach Freigabe.

## Implementierung und Architektur

- Placessenger ist ein Monorepo. Zuständigkeiten, VS-Code-Aufgaben und native Toolchains stehen in `docs/REPOSITORY_STRUCTURE.md`, `docs/DEVELOPMENT.md` und ADR-031. Pfadspezifische Copilot-Anweisungen stehen in `.github/instructions/`.
- Ändere nur den beauftragten Umfang; bevorzuge kleine, nachvollziehbare Änderungen.
- Erhalte bestehende Funktionalität; vermeide unnötiges Refactoring und externe Abhängigkeiten.
- Trenne UI, Fachlogik und Infrastruktur; berücksichtige Testbarkeit, Swift Concurrency, Thread Safety, Datenschutz, Sicherheit, Barrierefreiheit und mobile Hintergrundgrenzen.
- Verwende native iOS-Komponenten, sofern sinnvoll. Verändere Branding nicht ohne Auftrag.
- Akzeptierte ADRs und akzeptierte Einträge in `ARCHITECTURE_BASELINE.md` sind verbindlich. Ändere sie nicht stillschweigend. Neue weitreichende Entscheidungen sind als Proposed zu dokumentieren und mit dem Projektinhaber abzustimmen.
- Behandle offene Technologien nicht als beschlossen. Die Produktphilosophie hat Vorrang.
- Beachte das Versionsmanagement in `docs/DEVELOPMENT.md`: Bei Abschluss eines Entwicklungsmeilensteins eine fachliche Version vorschlagen und die Freigabe des Projektinhabers abwarten. Versionsnummern nicht eigenmächtig erhöhen; Xcode-Cloud-Buildnummern sind davon getrennt.
- Placessenger wird gemäß ADR-036 als Open-Source-Projekt unter `AGPL-3.0-only` vorbereitet; Rechte und Lizenzen Dritter bleiben unberührt. Neue Abhängigkeiten vor Aufnahme auf Herkunft und Lizenzkompatibilität prüfen und Lizenzhinweise erhalten. Lizenzrelevante Änderungen dem Projektinhaber mitteilen; Lizenzänderungen und zusätzliche Ausnahmen benötigen seine Freigabe.
- Keine Secrets, personenbezogenen Testdaten oder privaten Infrastrukturinformationen versionieren; Konfigurationsbeispiele verwenden Platzhalter. Sicherheitslücken vertraulich und verantwortungsvoll behandeln, nicht unnötig öffentlich offenlegen.
- Die in ADR-037 bis ADR-043 erfassten Produktbeschlüsse sind fachlich verbindlich, konkrete Store-Konfiguration, P2P-Technologie, Datenfelder, Gültigkeitsnachweise und UX-Details aber offen. Implementiere keine neuen Produktfunktionen allein aus diesen Dokumentationsbeschlüssen.

## Schutz von Xcode-Projekt und Deployment

- Keine unnötigen Änderungen an Xcode-Projektdateien. Prüfe zuerst das konkrete Format; setze niemals `project.pbxproj` voraus. Erhalte das Format und verwende kompatible Konfigurationsmechanismen.
- Vermeide großflächige Text-Ersetzungen. Ändere Projektdateien nur, wenn der konkrete Auftrag dies erfordert.
- Unmittelbar nach jeder Projektkonfigurationsänderung `xcodebuild -list -project <Projektpfad>` ausführen und danach die betroffene Build-Konfiguration prüfen. Schlägt die Prüfung fehl, keine weiteren Aufgaben beginnen. Eigene fehlerhafte Änderungen nur gezielt und ohne Überschreiben anderer Änderungen rückgängig machen; bei wiederholten Fehlern abbrechen und transparent berichten.
- Bundle Identifier, Signing Team, Provisioning, Entitlements, Xcode-Cloud-Workflows, App-Store-Connect-Konfiguration, App-Icons, Gerätefamilien, Versionen/Buildnummern und Export-Compliance-Einstellungen sind geschützt. Ohne ausdrücklichen Auftrag nicht ändern.
- Bei erstmaliger Einführung oder relevanter Änderung von Kryptografie, Schlüsselverwaltung, Netzwerkverschlüsselung, Signaturen, Authentifizierungsprotokollen oder Kryptografie-Abhängigkeiten einschließlich transitiver und P2P-Bibliotheken die Apple Export Compliance erneut prüfen. Den Projektinhaber bei möglicher Bewertungsänderung aktiv über Funktion, Bibliotheksversion, Algorithmen/Zweck, Plattformen/Release, bisherige Deklaration, empfohlene Fragebogenantwort, gegebenenfalls Info.plist-Änderung, Nachweise, Apple-Quellen und Unsicherheiten informieren; Details und zuletzt bestätigte Bewertung siehe `docs/SECURITY.md`.
- Bei möglicherweise veränderter Compliance vor TestFlight-Upload oder App-Store-Veröffentlichung die Bestätigung des Projektinhabers einholen. Weder Compliance-Deklarationen noch Info.plist-Werte eigenmächtig ändern.

## Tests, Git und Deployment

- Prüfe relevante Builds und Tests. Dokumentiere exakt die ausgeführten Befehle und deren Ergebnis. Ein Build beweist keine fachliche Korrektheit; ein Archive beweist keine Apple-Validierung.
- Behaupte keine nicht ausgeführten Tests, Builds, Validierungen oder TestFlight-Distributionen. Dokumentiere Fehler und verbleibende Risiken. Keine Lösungsschleifen ohne neue Erkenntnisse.
- Überschreibe keine uncommitteten Änderungen. Keine destruktiven Git-Befehle, automatischen Commits, Pushes, Merges, Force-Pushes oder Deployments ohne ausdrückliche Freigabe.
- Verändere Signing- oder Xcode-Cloud-Konfigurationen nicht ohne Auftrag; starte keine TestFlight-Distribution eigenständig.
- Commit-Überschriften nach `type(scope): concise description` auf Englisch formulieren; geeignete Typen und Scopes stehen in `docs/DEVELOPMENT.md`. Keine generischen Beschreibungen; Autorenschaft und Co-Author-Metadaten korrekt erhalten.
- Wesentliche Implementierungs-Commits benötigen einen aussagekräftigen englischen Body: soweit relevant Motivation, Änderungen, Auswirkungen, ADRs, tatsächlich ausgeführte und ausstehende Prüfungen, Einschränkungen sowie Migrations-/Deployment-Schritte. Kleine eindeutige Änderungen dürfen nur eine aussagekräftige Überschrift haben. Keine unbelegten Behauptungen oder unnötigen Dateilisten.
- Veröffentlichte Commits nicht umschreiben; kein Force-Push und kein eigenmächtiges Rebase veröffentlichter Historie.

## Learnings

Öffentliche Texte wie README und Roadmap sollen persönlich, natürlich und auch ohne technische Vorkenntnisse verständlich sein; die Ich-Perspektive des Entwicklers ist erlaubt. Placessenger ist ein persönliches Projekt eines einzelnen Entwicklers mit KI-Unterstützung: keine Teams, Biografien oder Erfolge erfinden und keine Unternehmenssprache oder generischen KI-Marketingformulierungen verwenden. Technische Dokumentation bleibt klar und präzise; Entscheidungen, Sicherheitsregeln, Nachweise und Status wie `Accepted`, `Proposed` und `Open` dürfen durch sprachliche Änderungen nicht abgeschwächt oder verändert werden.

## Roadmap nach einem Meilenstein mitpflegen

Nach jedem abgeschlossenen Entwicklungsmeilenstein und nach einer Rückmeldung des Projektinhabers, die den Status ändert, aktualisierst du ohne weitere Aufforderung die Roadmap. Das gehört zum Abschluss der Aufgabe.

- Prüfe den tatsächlichen Stand und die vorgesehenen Nachweise. Ein erfolgreicher Build allein bedeutet nicht, dass die App-Funktion auf einem iPhone geprüft ist. Eine Simulation ist kein Nachweis echter Vernetzung.
- Pflege Status, kurze öffentliche Texte und Änderungsdatum in `docs/roadmap.json`. Ein begonnenes Paket ist `in_progress`. Wenn etwas gebaut ist, aber wichtige Prüfungen oder persönliches Ausprobieren fehlen, verwende `needs_check`. Markiere es erst als `done`, wenn die vorgesehenen Nachweise und die gegebenenfalls nötige Bestätigung vorliegen. Bereits erteilte Bestätigungen nicht nochmals erfragen. Eine begonnene nächste Etappe darf entsprechend markiert werden; bloße Planung ist `planned`.
- Aktualisiere `docs/PROJECT_STATUS.md` mit tatsächlichen Ergebnissen, Nachweisen und noch fehlenden Prüfungen. Behalte ausführliche Beschlüsse und Abnahmekriterien in `docs/ROADMAP.md` bei.
- Führe `python3 scripts/update_roadmap.py` aus. Dadurch werden `docs/assets/placessenger-roadmap.svg` und ausschließlich die markierten Übersichten in `README.md` und `docs/ROADMAP.md` aktualisiert. Diese erzeugten Teile nicht von Hand bearbeiten.
- Führe danach `python3 scripts/update_roadmap.py --check` aus. Behebe Abweichungen vor dem Abschlussbericht. Wenn Python 3 fehlt, nenne genau die ausstehende Aktualisierung; behaupte keinen erledigten Dokumentationsschritt.
- Unter der großen Überschrift der Roadmap-Grafik steht der Claim „Die Welt ist kein Feed.“. Benenne die KI-Unterstützung im Projekttext und in der README.
- Prüfe den öffentlichen Ton: Placessenger ist ein persönliches Projekt eines Entwicklers mit KI-Unterstützung. Schreibe einfach und konkret, bei Bedarf in der Ich-Perspektive. Keine erfundenen Teams oder Unternehmenssprache. Benenne klar, was schon klappt und was noch nicht geprüft wurde. Architektur- und Sicherheitsdokumentation behalten ihre fachliche Präzision und ihren Entscheidungsstatus.
- Berichte kurz, welche Etappe ihren Status geändert hat. Wenn sich der Status nicht geändert hat, erzeuge keinen unnötigen Datums- oder Dokumentations-Diff.

Diese laufende Pflege ändert die bestehenden Regeln für Architekturentscheidungen, Abnahme, Commit, Push, Merge, Versionierung und Veröffentlichung nicht. Ein aktualisierter Stand ist keine eigenständige Erlaubnis zum Veröffentlichen.

## Nach jeder Aufgabe

Berichte über geänderte Dateien, Umfang, tatsächliche Testergebnisse und Build-Status, relevante Architekturentscheidungen, offene Punkte und Risiken, nicht ausgeführte Prüfungen sowie Abweichungen. Nenne ausdrücklich Branch, Implementierungs-, Test-, Commit-, Merge- und Push-Status, Sauberkeit des Arbeitsbaums und gegebenenfalls ausstehende Abnahme. Code und Tests allein schließen einen Auftrag nicht automatisch ab.

Wenn Abnahme erforderlich ist, vorher weder committen noch mergen. Nach ausdrücklicher Abnahme beauftragte Commit-, Merge- und Push-Schritte kontrolliert ausführen und prüfen; jeder Schritt benötigt die jeweilige Freigabe. Vor einem neuen Entwicklungsauftrag muss der Ausgangsstand gesichert und nachvollziehbar sein. Aktualisiere `docs/PROJECT_STATUS.md` bei einer tatsächlichen Änderung des Projektstands; andere Dokumente nur bei inhaltlicher Änderung.
