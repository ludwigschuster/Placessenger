# ADR-034 – Lokale Persistenz und Backup-Verhalten

- **Status:** Accepted
- **Datum:** 22. Dezember 2026
- **Entscheidung:** Projektinhaber
- **Herkunft:** Acht ausdrücklich freigegebene Architekturentscheidungen zur lokalen Persistenz.

## Kontext

ADR-032 trennt Pee-Inhalte, Metadaten, Autorenkontrolle und lokale Replikate fachlich, ließ aber Persistenz und Backup-Verhalten offen. Der nächste iOS-Prototyp-Schritt benötigt dauerhafte lokale Speicherung, ohne zentrale Inhaltsablage, unbewusste Replikation oder eine Vermischung von Domain und Plattformtechnik einzuführen.

## Entscheidung

1. Die iOS-Anwendung verwendet **SwiftData** für die lokale Persistenz. Das Domain Model bleibt SwiftData-unabhängig; Zugriff erfolgt über `PeeRepository`. SwiftData-Abbildung und `InMemoryPeeRepository` sind getrennte Implementierungen.
2. **CloudKit ist ausdrücklich deaktiviert.**
3. Eigene Pees, bewusst abgerufene fremde Pees, ihre Metadaten und lokale Replikate werden vom regulären Betriebssystem- und Cloud-Backup ausgeschlossen. Allgemeine, nicht sensible App-Einstellungen dürfen davon getrennt gesichert werden.
4. Der dauerhafte Store liegt im App-Container unter `Application Support/Placessenger/SensitivePees/Pees.store`. Sensible Dateien und vorhandene Datenbank-Nebendateien erhalten das Dateisystemattribut `isExcludedFromBackup`; die Markierung wird bei Initialisierung und relevanten Repository-Operationen erneuert.
5. Die initiale SwiftData-Version ist `1.0.0` und ist als `VersionedSchema` mit Migrationsplan deklariert.
6. Ein Gerätewechsel soll später perspektivisch durch eine bewusste, direkte und autorisierte Geräteübertragung möglich sein. Das ist keine Freigabe zur Implementierung dieses Ablaufs oder automatischer Wiederherstellung.
7. Vor produktiver Nutzung ist gerätegebundene Verschlüsselung der sensiblen lokalen Daten erforderlich. Die konkrete kryptografische Architektur wird in einem separaten ADR entschieden und ist nicht Teil dieser Implementierung.
8. Der Verlust lokaler Pees bei Geräteverlust oder App-Deinstallation ist ausdrücklich akzeptiert. Eine spätere bewusste und autorisierte Gerätemigration ist ein wichtiger eigener Entwicklungsmeilenstein, kein automatisches Backup oder Wiederherstellungsverfahren.

## Konsequenzen und Grenzen

- Backup-Ausschluss ist eine Betriebssystem-Anweisung und **keine kryptografische Garantie** gegen Kopien oder Zugriff. Die Implementierung ist ein lokaler Entwicklungsstand, nicht für produktive sensible Daten freigegeben.
- Sensible lokale Pee-Daten können bei Geräteverlust oder Deinstallation verloren gehen; dies ist für den aktuellen Entwicklungsstand bewusst akzeptiert.
- Ein lokaler Eintrag begründet weder globale Veröffentlichung noch Gültigkeit. Es werden keine Authentisierungsinformationen, Gültigkeitsnachweise oder globalen Veröffentlichungsbestätigungen erzeugt.
- Wiederhergestellte Pees durchlaufen nicht erneut die altersabhängige Standortfix-Prüfung aus ADR-033; der ursprüngliche Veröffentlichungszeitpunkt und Widerrufszustand bleiben erhalten.
- Derselbe unveränderte Pee kann idempotent gespeichert werden. Identitäts-/Inhalts- oder Replikatquellenkonflikte werden gemeldet; ein terminal widerrufener Pee kann nicht reaktiviert werden.
- Demo- und Preview-Daten bleiben im In-Memory-Repository. SwiftData wird nicht in den simulierten Veröffentlichungsablauf integriert.
- Die Persistenztests prüfen einen dateibasierten Store, Neuinitialisierung, Zustandswiederherstellung, Konflikte, Initialisierungsfehler sowie Backup-Attribute auf dem Store und synthetischen SQLite-WAL-/SHM-Nebendateien auf dem lokalen Testhost. iOS-Geräte- und tatsächliche Backup-/Restore-Verifikation stehen noch aus.

## Offene Fragen

- Konkrete gerätegebundene Verschlüsselungs- und Schlüsselverwaltungsarchitektur (vor produktiver Nutzung).
- Migrations- und Wiederherstellungsverfahren über zukünftige Schema-Versionen; aktuell existiert nur Version 1.0.0 ohne Migrationsstufen.
- Autorisierung, Nutzungsfluss, Interoperabilität und Fehlerverhalten einer späteren direkten Geräteübertragung.
- Speichergrenzen, Aufbewahrung, Löschverhalten und Verifikation des Backup-Ausschlusses auf realen iOS-Geräten sowie in tatsächlichen OS-/Cloud-Backups.

## Verwandte ADRs

ADR-004 – Dezentrale Inhaltspeicherung; ADR-006 – Bewusster Inhaltsabruf; ADR-013 – Dezentrale Replikation; ADR-015 – Globaler Kill Switch / Widerruf; ADR-016 – Zentrale Gültigkeitsverwaltung; ADR-017 – Synchronisierte Löschung lokaler Kopien; ADR-029 – Passive Replikation; ADR-031 – Monorepo und native Entwicklungsumgebung; ADR-032 – Pee Domain Model; ADR-033 – Standortfix-Qualität bei Pee-Erstellung.
