# Sicherheit und Export Compliance

## Sicherheitsstatus

Die Sicherheitsarchitektur ist im aktuellen UI-Prototyp **nicht produktiv implementiert**. Die Repository-Prüfung fand keine eigene Verschlüsselung, CryptoKit-, Security- oder CommonCrypto-Verwendung, kryptografischen Algorithmen, externen kryptografischen Pakete, Netzwerk-/P2P-Kommunikation, Authentifizierung oder Schlüsselverwaltung. Die App verwendet lokale Mockdaten im Arbeitsspeicher. Es wurden im Quellcode keine Netzwerk-APIs gefunden. Das ist eine Momentaufnahme des untersuchten Repository-Stands, keine Garantie über zukünftige Builds oder außerhalb des Repositorys eingebundene Toolchain-Komponenten.

Vorgesehen beziehungsweise diskutiert, aber nicht implementiert: kryptografische Identitäten, geeignete Signaturverfahren, verschlüsselte Peer-to-Peer-Kommunikation, E2E-Verschlüsselung (bisher Proposed), sichere Schlüsselverwaltung, zeitlich begrenzte Gültigkeitsnachweise und Widerruf. Konkrete Verfahren sind offen. Keine selbst erfundenen kryptografischen Algorithmen.

## Sicherheitsregeln

- Keine Secrets, API-Schlüssel, Zugangsdaten oder privaten Schlüssel im Git-Repository oder im Quellcode.
- Sensible Informationen nicht unnötig protokollieren.
- Datenschutz und Datensparsamkeit gelten für Inhalt **und Metadaten**. Ein Backend ohne Nachrichteninhalte ist nicht automatisch frei von personenbezogenen Daten.
- Sicherheitsrelevante Architekturentscheidungen benötigen eigene ADRs und angemessene Prüfung.
- Sichere Speicherung, Authentisierung, Autorisierung, Integrität, Schlüsselrotation, Wiederherstellung und Missbrauchsmodellierung sind vor produktiver Kommunikation zu entwerfen.

## Grenzen dezentraler Datenhoheit

Widerruf kann regelkonforme Clients zur Unzugänglichmachung/Löschung anweisen, aber keine absolute Löschung von Screenshots, exportierten Kopien, Backups, offline befindlichen oder manipulierten Clients garantieren. Offline-Geräte können Änderungen verzögert erhalten. Diese Grenzen dürfen in Produkt- oder Datenschutztexten nicht verschleiert werden.

## Export Compliance

Apple-Info.plist-Schlüssel: `ITSAppUsesNonExemptEncryption`. Im aktuellen untersuchten `project.xcproj` ist in den ermittelten Build Settings keine entsprechende `INFOPLIST_KEY_ITSAppUsesNonExemptEncryption`-Einstellung vorhanden; der Schlüssel wurde nicht in einer vom Repository gelieferten zusätzlichen Info.plist gefunden. Die Info.plist wird mit `GENERATE_INFOPLIST_FILE = YES` automatisch erzeugt. Der gesetzte Wert `NO` ist daher **im gegenwärtig geprüften Repository-Stand nicht nachgewiesen**. Frühere Archive oder Aussagen sind kein aktueller Nachweis; diese Dokumentationsaufgabe verändert die Einstellung nicht.

Export Compliance muss anhand des konkreten App-Bundles und Apples aktueller Anforderungen geprüft werden. Sobald geplante Verschlüsselung, Kryptografie-Bibliotheken oder Peer-to-Peer-Kommunikation implementiert werden, ist die Klassifizierung zwingend erneut zu prüfen. `NO` darf nicht ungeprüft fortgeschrieben werden. Ein erfolgreicher Build oder Archive ist keine App-Store-Connect-Validierung.
