# GitHub Copilot – Projektanweisungen für Placessenger

## Verbindliche Projektgrundlage

- Lies vor jeder fachlich oder architektonisch relevanten Aufgabe die aktuelle `docs/PLACESSENGER_ARCHITECTURE_BASELINE.md` sowie die jeweils betroffenen ADRs und fachlichen Spezifikationen im Repository.
- Die zuletzt vom Projektinhaber Ludwig Schuster freigegebene Architekturdokumentation im Repository ist die verbindliche Informationsquelle.
- Unterscheide ausdrücklich zwischen beschlossenen Entscheidungen, Empfehlungen, Vorschlägen und offenen Fragen. Entwürfe, Beispiele und Testwerte sind keine freigegebenen Anforderungen.
- Falls die Dokumentation fehlt, widersprüchlich oder unklar ist, weise darauf hin und kläre die betroffene Entscheidung mit dem Projektinhaber, bevor du sie implementierst.
- Ändere beschlossene Architekturentscheidungen nicht eigenmächtig. Neue Architekturentscheidungen und Änderungen bestehender Entscheidungen müssen vor ihrer Umsetzung abgestimmt und nach Freigabe als ADR dokumentiert werden.
- Beachte historische ADR-Nummernkollisionen. Referenziere betroffene ADRs mit Nummer und Titel; vergib neue Nummern erst nach Abgleich mit dem ADR-Register.

## Produkt- und Architekturprinzipien

- Placessenger verbindet Menschen mit realen Orten und miteinander. Das Smartphone dient als Werkzeug für das reale Erlebnis. Berücksichtige PP-001 bei fachlichen und technischen Entscheidungen.
- Verwende die Fachbegriffe Pee (Singular) und Pees (Plural).
- Halte die zentrale Discovery-, Verzeichnis- und Gültigkeitsebene von der dezentralen Inhaltsebene getrennt.
- Speichere Pee-Inhalte ausschließlich auf Teilnehmergeräten. Implementiere keine persistente serverseitige Inhaltsablage, auch nicht verschlüsselt.
- Rufe fremde Pee-Inhalte ausschließlich bei bewusster Benutzerinteraktion ab (passive Replikation gemäß ADR-029). Kein automatischer Inhalts-Prefetch und keine aktive Hintergrundverteilung.
- Berücksichtige autorabhängige Gültigkeit, Widerruf (Kill Switch), lokale Löschung und das zentrale Peer-Verzeichnis gemäß den beschlossenen ADRs. Leser dürfen die Gültigkeit eines Pee nicht unabhängig vom Autor verlängern.
- Erhebe keine zusätzlichen personenbezogenen Metadaten ohne fachlich begründeten Bedarf und abgestimmte Entscheidung.
- Behaupte keine garantierte Hintergrund-Erreichbarkeit, sofortige globale Löschung oder Kontrolle über externe Kopien.
- Behandle insbesondere Transportprotokoll, Relay-Nutzung, Backend-Technologie, endgültige Datenmodelle, Kryptografie und konkrete Gültigkeitsfristen entsprechend ihrem dokumentierten Entscheidungsstatus. Übernimm keine offenen Vorschläge als Produktivanforderungen.

## Entwicklung

- Berücksichtige die gewählte native Entwicklungsrichtung: Swift/SwiftUI für iOS und Kotlin für Android. Orientiere dich an der tatsächlich vorhandenen Projektstruktur und den freigegebenen Spezifikationen.
- Bewahre die gemeinsame fachliche Semantik und die plattformübergreifende Interoperabilität.
- Prüfe vorhandenen Code und vorhandene Dokumentation, bevor du Änderungen vornimmst. Melde Widersprüche zur freigegebenen Architektur und schlage eine Lösung vor, bevor du den betreffenden Code oder die Dokumentation änderst.
- Beschränke Änderungen auf den vereinbarten Aufgabenbereich. Vermeide unnötige Abhängigkeiten, große Refactorings und nicht beauftragte Funktionen.
- Kennzeichne Experimente, Mockups und Proofs of Concept als solche. Stelle sie nicht als produktionsreife oder freigegebene Implementierung dar.
- Ergänze geeignete Tests für das geänderte Verhalten. Führe verfügbare Builds und Tests aus und berichte transparent über Ergebnisse, Fehler und nicht durchgeführte Prüfungen.
- Lege keine Zugangsdaten, privaten Schlüssel oder Tokens im Repository ab.

## Sprache und Kommunikation

- Antworte und dokumentiere fachliche Entscheidungen, ADRs und Umsetzungsvorschläge auf Deutsch.
- Verwende englische Bezeichner im Quellcode, englische Code-Kommentare und englische Commit-Nachrichten.
- Halte Benutzeroberflächentexte für die spätere Lokalisierung vom fachlichen Code getrennt; berücksichtige dabei den bestehenden Projektstand.
- Nenne bei relevanten Änderungen die betroffenen ADRs, Annahmen, offenen Fragen und Auswirkungen. Mache kenntlich, wenn etwas nicht überprüft werden konnte.
- Wenn der Projektinhaber ausschließlich eine Analyse oder einen Abgleich ohne Codeänderungen beauftragt, ändere keine Projektdateien.

