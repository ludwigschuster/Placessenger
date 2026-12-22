# Sicherheit und Export Compliance

## Sicherheitsstatus

Die Sicherheitsarchitektur ist **nicht produktiv implementiert**. Die iOS-App verbindet die lokale Text-Pee-Erstellung und die Karte mit der SwiftData-Persistenz gemäß ADR-034. Die Karte verwendet Apple MapKit als Kartendienst; Kartenanfragen können Daten zum angezeigten Kartenausschnitt an Apple übermitteln. Eine Übertragung von Pee-Inhalten ist weder freigegeben noch implementiert. Der Store besitzt keine implementierte gerätegebundene Verschlüsselung; eigene Kryptografiealgorithmen, CryptoKit-/Security-/CommonCrypto-Nutzung, externe Kryptografiepakete, Placessenger-Backend- oder P2P-Kommunikation, produktive Authentifizierung und Schlüsselverwaltung sind nicht implementiert. Ausschließlich nicht vertrauliche Inhalte für den kontrollierten lokalen Test verwenden. Das ist eine Momentaufnahme des untersuchten Repository-Stands, keine Garantie über zukünftige Builds oder außerhalb des Repositorys eingebundene Toolchain-Komponenten.

Vorgesehen beziehungsweise diskutiert, aber nicht implementiert: kryptografische Identitäten, geeignete Signaturverfahren, verschlüsselte Peer-to-Peer-Kommunikation, E2E-Verschlüsselung (bisher Proposed), sichere Schlüsselverwaltung, zeitlich begrenzte Gültigkeitsnachweise und Widerruf. Konkrete Verfahren sind offen. Keine selbst erfundenen kryptografischen Algorithmen.

## Sicherheitsregeln

- Keine Secrets, API-Schlüssel, Zugangsdaten oder privaten Schlüssel im Git-Repository oder im Quellcode.
- Sensible Informationen nicht unnötig protokollieren.
- Datenschutz und Datensparsamkeit gelten für Inhalt **und Metadaten**. Ein Backend ohne Nachrichteninhalte ist nicht automatisch frei von personenbezogenen Daten.
- Sicherheitsrelevante Architekturentscheidungen benötigen eigene ADRs und angemessene Prüfung.
- Sichere Speicherung, Authentisierung, Autorisierung, Integrität, Schlüsselrotation, Wiederherstellung und Missbrauchsmodellierung sind vor produktiver Kommunikation zu entwerfen.

## Lokale Pee-Persistenz

ADR-034 legt SwiftData ohne CloudKit fest und schließt eigene sowie bewusst abgerufene fremde Pee-Daten über `isExcludedFromBackup` vom regulären OS-/Cloud-Backup aus. Dieser Dateisystemhinweis ist keine Verschlüsselung und keine kryptografische Garantie gegen Kopieren oder Zugriff. Die aktuelle Implementierung besitzt keine gerätegebundene Verschlüsselung und ist ausschließlich ein lokaler Entwicklungsstand; gerätegebundene Verschlüsselung muss vor produktiver Nutzung in einem separaten ADR entschieden und umgesetzt werden. Die Attribute wurden mit dateibasierten Tests auf dem lokalen macOS-Testhost geprüft, aber noch nicht auf einem iOS-Gerät oder anhand tatsächlicher Backups.

Der Verlust lokaler Pee-Daten durch Geräteverlust oder Deinstallation ist im aktuellen Entwicklungsstand ausdrücklich akzeptiert. Eine spätere bewusste, autorisierte Gerätemigration ist ein eigener Meilenstein; bis dahin ist keine automatische Wiederherstellung vorgesehen.

Die installationslokale Testidentität und eine Kennung für eine noch unbestätigte Speicherung befinden sich ebenfalls im ausgeschlossenen Verzeichnis. Die Kennung enthält keinen Pee-Inhalt; ihr Backup-Ausschluss wurde auf dem macOS-Testhost geprüft, nicht durch einen Geräte-/Restore-Test.

## Grenzen dezentraler Datenhoheit

Widerruf kann regelkonforme Clients zur Unzugänglichmachung/Löschung anweisen, aber keine absolute Löschung von Screenshots, exportierten Kopien, Backups, offline befindlichen oder manipulierten Clients garantieren. Offline-Geräte können Änderungen verzögert erhalten. Diese Grenzen dürfen in Produkt- oder Datenschutztexten nicht verschleiert werden.

## Export Compliance

Apple-Info.plist-Schlüssel: `ITSAppUsesNonExemptEncryption`. Im aktuellen untersuchten `project.xcproj` ist in den ermittelten Build Settings keine entsprechende `INFOPLIST_KEY_ITSAppUsesNonExemptEncryption`-Einstellung vorhanden; der Schlüssel wurde nicht in einer vom Repository gelieferten zusätzlichen Info.plist gefunden. Die Info.plist wird mit `GENERATE_INFOPLIST_FILE = YES` automatisch erzeugt. Der gesetzte Wert `NO` ist daher **im gegenwärtig geprüften Repository-Stand nicht nachgewiesen**. Frühere Archive oder Aussagen sind kein aktueller Nachweis; diese Dokumentationsaufgabe verändert die Einstellung nicht.

Export Compliance muss anhand des konkreten App-Bundles und Apples aktueller Anforderungen geprüft werden. Sobald geplante Verschlüsselung, Kryptografie-Bibliotheken oder Peer-to-Peer-Kommunikation implementiert werden, ist die Klassifizierung zwingend erneut zu prüfen. `NO` darf nicht ungeprüft fortgeschrieben werden. Ein erfolgreicher Build oder Archive ist keine App-Store-Connect-Validierung.
