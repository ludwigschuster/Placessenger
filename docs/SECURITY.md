# Sicherheit und Export Compliance

## Sicherheitsstatus

Die Sicherheitsarchitektur ist **nicht produktiv implementiert**. Die iOS-App verbindet die lokale Text-Pee-Erstellung und die Karte mit der SwiftData-Persistenz gemäß ADR-034. Die Karte verwendet Apple MapKit als Kartendienst; Kartenanfragen können Daten zum angezeigten Kartenausschnitt an Apple übermitteln. Eine Übertragung von Pee-Inhalten ist weder freigegeben noch implementiert. Der Store besitzt keine implementierte gerätegebundene Verschlüsselung; eigene Kryptografiealgorithmen, CryptoKit-/Security-/CommonCrypto-Nutzung, externe Kryptografiepakete, Placessenger-Backend- oder P2P-Kommunikation, produktive Authentifizierung und Schlüsselverwaltung sind nicht implementiert. Ausschließlich nicht vertrauliche Inhalte für den kontrollierten lokalen Test verwenden. Das ist eine Momentaufnahme des untersuchten Repository-Stands, keine Garantie über zukünftige Builds oder außerhalb des Repositorys eingebundene Toolchain-Komponenten.

Vorgesehen beziehungsweise diskutiert, aber nicht implementiert: kryptografische Identitäten, geeignete Signaturverfahren, verschlüsselte Peer-to-Peer-Kommunikation, E2E-Verschlüsselung (bisher Proposed), sichere Schlüsselverwaltung, zeitlich begrenzte Gültigkeitsnachweise und Widerruf. Konkrete Verfahren sind offen. Keine selbst erfundenen kryptografischen Algorithmen.

## Sicherheitsregeln

- Keine Secrets, API-Schlüssel, Zugangsdaten oder privaten Schlüssel im Git-Repository oder im Quellcode.
- Sicherheitslücken vertraulich und verantwortungsvoll behandeln; Details nicht unnötig öffentlich offenlegen. Als Meldeweg ist GitHub Private Vulnerability Reporting vorgesehen; dessen Aktivierung und Verfügbarkeit sind noch nicht bestätigt.
- Sensible Informationen nicht unnötig protokollieren.
- Datenschutz und Datensparsamkeit gelten für Inhalt **und Metadaten**. Ein Backend ohne Nachrichteninhalte ist nicht automatisch frei von personenbezogenen Daten.
- Sicherheitsrelevante Architekturentscheidungen benötigen eigene ADRs und angemessene Prüfung.
- Sichere Speicherung, Authentisierung, Autorisierung, Integrität, Schlüsselrotation, Wiederherstellung und Missbrauchsmodellierung sind vor produktiver Kommunikation zu entwerfen.

## Sicherheitslücken melden

Nach Aktivierung bitte vertrauliche Meldungen über **Security → Advisories → Report a vulnerability** im GitHub-Repository einreichen, nicht über öffentliche Issues. Die Einrichtung erfolgt durch den Entwickler unter **Settings → Advanced Security → Private vulnerability reporting → Enable**; anschließend muss die Meldefunktion überprüft werden. GitHub beschreibt diese Funktion für öffentliche Repositories. Falls die Aktivierung vorher nicht verfügbar ist, muss sie unmittelbar mit der öffentlichen Freigabe erfolgen. Bis zur bestätigten Aktivierung ist dieser Meldeweg nicht einsatzbereit; eine alternative Kontaktadresse ist nicht festgelegt. [GitHub-Anleitung](https://docs.github.com/en/code-security/how-tos/report-and-fix-vulnerabilities/configure-vulnerability-reporting/configuring-private-vulnerability-reporting-for-a-repository).

## Lokale Pee-Persistenz

ADR-034 legt SwiftData ohne CloudKit fest und schließt eigene sowie bewusst abgerufene fremde Pee-Daten über `isExcludedFromBackup` vom regulären OS-/Cloud-Backup aus. Dieser Dateisystemhinweis ist keine Verschlüsselung und keine kryptografische Garantie gegen Kopieren oder Zugriff. Die aktuelle Implementierung besitzt keine gerätegebundene Verschlüsselung und ist ausschließlich ein lokaler Entwicklungsstand; gerätegebundene Verschlüsselung muss vor produktiver Nutzung in einem separaten ADR entschieden und umgesetzt werden. Die Attribute wurden mit dateibasierten Tests auf dem lokalen macOS-Testhost geprüft, aber noch nicht auf einem iOS-Gerät oder anhand tatsächlicher Backups.

Der Verlust lokaler Pee-Daten durch Geräteverlust oder Deinstallation ist im aktuellen Entwicklungsstand ausdrücklich akzeptiert. Eine spätere bewusste, autorisierte Gerätemigration ist ein eigener Meilenstein; bis dahin ist keine automatische Wiederherstellung vorgesehen.

Die installationslokale Testidentität und eine Kennung für eine noch unbestätigte Speicherung befinden sich ebenfalls im ausgeschlossenen Verzeichnis. Die Kennung enthält keinen Pee-Inhalt; ihr Backup-Ausschluss wurde auf dem macOS-Testhost geprüft, nicht durch einen Geräte-/Restore-Test.

## Grenzen dezentraler Datenhoheit

Widerruf kann regelkonforme Clients zur Unzugänglichmachung/Löschung anweisen, aber keine absolute Löschung von Screenshots, exportierten Kopien, Backups, offline befindlichen oder manipulierten Clients garantieren. Offline-Geräte können Änderungen verzögert erhalten. Diese Grenzen dürfen in Produkt- oder Datenschutztexten nicht verschleiert werden.

Die am 24./25. Dezember 2026 bewusst bestätigte beidseitige Blockierung bewirkt in regelkonformen Clients, dass die betroffenen Accounts einander weder über Profile, Pees noch Kartenmarkierungen sehen noch neue soziale Interaktionen ausführen können. Vorhandene Kopien dürfen für berechtigte Dritte weiterverteilte P2P-Quellen bleiben; der jeweilige betroffene Nutzer erhält durch die Blockierung weder neue Lese-/Abrufrechte noch weitere Sichtbarkeit auf die blockierte Person. Die gewollte Weiterverteilung vorhandener Kopien ist kein globaler Widerruf und kein Löschgrund.

Reaktionen speichern ihre Inhalte dezentral. Sie sind keine privaten Backend-Nachrichten und werden mit dem Gültigkeitsende ihres konkreten Pee ungültig.

## Export Compliance

### Letzte dokumentierte Bewertung

Eine vom Projektinhaber **bestätigte** Export-Compliance-Bewertung für einen identifizierten Build ist nicht dokumentiert. Die folgende technische Einschätzung vom 22. Dezember 2026 ist vorläufig und keine rechtliche Entscheidung oder App-Store-Connect-Freigabe:

- Geprüft wurde der unveränderte iOS-Quellstand von Commit `f9bb624fa7c729129055bd881518f04a214d82d0` (iOS-Tree `00c76d41a6c880e34527200092d956edebd1cb94`) sowie ein damit lokal erzeugter, **unsignierter iOS-Release-Build** mit Xcode 27.3. Er ist kein Archive und nicht notwendigerweise mit einem ausgelieferten TestFlight-Build identisch.
- Im App-Quellcode wurden keine eigenen Kryptografiealgorithmen, zusätzlichen Inhaltsverschlüsselungen, kryptografischen Signaturen, Schlüsselverwaltungen, kryptografischen Prüfsummen oder expliziten HTTPS-Clients gefunden. UUIDs sind hier Identifikatoren, keine Signaturen oder Verschlüsselung. Der SwiftPM-Abhängigkeitsgraph enthält keine externen Pakete; im Xcode-Projekt und untersuchten Release-App-Bundle wurden keine mitgelieferten Drittanbieter-Frameworks gefunden. Das Bundle linkt Apple-Systemframeworks einschließlich MapKit sowie die Apple-Swift-Runtime. Ein Link-Nachweis allein belegt nicht den gesamten transitiven internen Funktionsumfang von Apple-Systemkomponenten.
- Apple-Systemfunktionen können Betriebssystem- und Netzwerkverschlüsselung einsetzen. MapKit kann für Kartenanfragen Apple-Netzwerkdienste verwenden; Protokoll, Algorithmen und tatsächliche Laufzeitverbindungen wurden hier nicht gemessen. Keine Aussage über fehlende Betriebssystemverschlüsselung oder über den Schutz der Pee-Daten ableiten. Es gibt keinen implementierten P2P-Transport; dessen spätere Kryptografie ist offen.
- Der separate Go-Backend-Abhängigkeitsgraph enthält unter anderem `crypto/tls` und kryptografische Standardbibliotheken; `pgx` unterstützt verschlüsselte Datenbankverbindungen. Die vorliegende private Compose-Testkonfiguration setzt `sslmode=disable`. Ein verschlüsselter Datenbankbetrieb wurde nicht getestet. Backend-Code und seine Abhängigkeiten sind nicht Bestandteil des untersuchten iOS-Bundles.
- Die generierte Release-`Info.plist` enthält `ITSAppUsesNonExemptEncryption` nicht. Es wurde kein Wert geändert. Aus dem lokalen Build folgt weder der Wert in einem bereits hochgeladenen Build noch dessen tatsächliche App-Store-Connect-Deklaration.

**Vorläufige Empfehlung:** Falls der aktuelle App-Store-Connect-Dialog zwischen proprietären oder außerhalb von Apple-Betriebssystemfunktionen verwendeten Standardalgorithmen und „None of the algorithms mentioned above“ unterscheidet, spricht der geprüfte Stand für **„None of the algorithms mentioned above“** – nicht für die pauschale Behauptung, dass Apple-Systemfunktionen keine Verschlüsselung verwenden. Dialogwortlaut, konkreten Distributionsbuild und alle Abhängigkeiten vor der Auswahl erneut prüfen. Ein `ITSAppUsesNonExemptEncryption`-Wert **`NO`** ist technisch nur unter der bestätigten Voraussetzung empfehlenswert, dass ausschließlich nicht deklarationspflichtige beziehungsweise keine Verschlüsselung verwendet wird. Ohne Bestätigung bleibt der Schlüssel unverändert.

Apple nennt bei ausschließlich im Apple-Betriebssystem enthaltener Verschlüsselung keine in App Store Connect hochzuladenden Verschlüsselungsunterlagen. Je nach tatsächlicher Funktion und Vertrieb können andere Unterlagen, französische Meldungen oder eine US-Jahresmeldung erforderlich sein. Der Projektinhaber muss den konkreten Fragebogen und seine rechtlichen Pflichten selbst prüfen; Apple oder qualifizierte Beratung kann erforderlich sein. Es wurde weder ein Fragebogen beantwortet noch ein Upload vorgenommen.

Quellen: [Apple: Export-Compliance-Überblick](https://developer.apple.com/help/app-store-connect/manage-app-information/overview-of-export-compliance/), [Apple: erforderliche Dokumentation](https://developer.apple.com/help/app-store-connect/reference/app-information/export-compliance-documentation-for-encryption/), [Apple: Exportvorschriften](https://developer.apple.com/documentation/security/complying-with-encryption-export-regulations), [Apple: Info.plist-Schlüssel](https://developer.apple.com/documentation/bundleresources/information-property-list/itsappusesnonexemptencryption) und [Apple: TestFlight-Builds](https://developer.apple.com/help/app-store-connect/test-a-beta-version/provide-export-compliance-information-for-beta-builds/).

### Verbindliche erneute Prüfung

Bei erstmaliger Einführung oder relevanter Änderung kryptografischer Verfahren, Schlüsselverwaltung, Netzwerkverschlüsselung, Signaturen, Authentifizierungsprotokolle oder kryptografischer Drittanbieterbibliotheken sind die Auswirkungen auf Apple Export Compliance zu prüfen. Dies umfasst direkte und transitive Abhängigkeiten sowie zukünftige P2P-Bibliotheken und die tatsächlich betroffenen Release-Konfigurationen.

Sobald sich die bisherige Bewertung ändern könnte, muss der Agent den Projektinhaber aktiv und ausdrücklich informieren. Der Hinweis enthält:

- neue Funktion, Bibliotheksname und -version sowie verwendete Algorithmen und deren Zweck;
- betroffene Plattformen und Release-Konfigurationen sowie Abgleich mit der bisherigen Export-Compliance-Deklaration;
- konkrete Empfehlung für den aktuellen App-Store-Connect-Fragebogen, gegebenenfalls nötige Info.plist-Änderungen und weitere Nachweise;
- offizielle Apple-Quellen und verbleibende Unsicherheiten.

Vor einem weiteren TestFlight-Upload oder einer App-Store-Veröffentlichung bei möglicherweise veränderter Compliance ist die Bestätigung des Projektinhabers einzuholen. Keine eigenmächtige Compliance-Deklaration und kein eigenmächtiger Wechsel der Info.plist-Werte. Die jeweils letzte **bestätigte** Bewertung ist hier mit geprüftem Commit beziehungsweise Build und ihrem Bestätigungsstand zu dokumentieren; eine technische Empfehlung ist nicht als bestätigt auszugeben.
