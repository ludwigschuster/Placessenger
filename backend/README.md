# Backend Foundation

Technische Grundlage gemäß [ADR-035](../docs/adr/ADR-035-backend-technology-and-infrastructure.md): ein Go-Prozess mit `GET /healthz` und `GET /readyz`, PostgreSQL-Anbindung und versionierter PostGIS-Initialisierung. Kein fachlicher API-Endpunkt und keine Inhalts-, Identitäts- oder Metadatenverwaltung. Der Vertrag der technischen Endpunkte steht in [openapi.yaml](openapi.yaml); eine fachliche API-Versionierung ist noch nicht entschieden.

## Struktur

- `cmd/server/`: Start, Abbruchsignale, HTTP-Timeouts und kontrolliertes Beenden.
- `internal/config/`: Umgebungsvariablen und Passwortdatei.
- `internal/api/`: technische HTTP-Endpunkte.
- `internal/database/`: Verbindungspool, technische Migration und Readiness.
- `internal/database/migrations/`: versionierte SQL-Migrationen.

Go `1.27.5` und PostgreSQL-Treiber `github.com/jackc/pgx/v5` `v5.13.0` sind festgelegt. `pgx` stellt den PostgreSQL-Treiber und Verbindungspool bereit; HTTP und Konfiguration nutzen die Standardbibliothek. Projektversion und Protokollversion werden dadurch nicht vergeben.

`LISTEN_ADDRESS` ist optional und standardmäßig `127.0.0.1:8080`; Compose setzt containerintern `:8080` und veröffentlicht den Port standardmäßig nur auf dem Host-Loopback. `DATABASE_URL` muss eine PostgreSQL-URL ohne Passwort und mit explizitem `sslmode` sein; `DATABASE_PASSWORD_FILE` bezeichnet eine lesbare Datei mit dem Passwort. Keine realen Zugangsdaten in URL, Quelltext, Git oder Logs. Die Compose-Testkonfiguration deaktiviert TLS **nur im privaten Containernetz**; sie ist keine freigegebene öffentliche oder produktive Sicherheitskonfiguration.

`/healthz` prüft nur den HTTP-Prozess. `/readyz` prüft den Migrationsstand, eine Datenbankverbindung und eine PostGIS-Distanzberechnung mit synthetischen Koordinaten; bei Ausfall antwortet er mit `503` und ohne interne Details. Die Initialisierung wird bei einem anfänglichen Datenbankausfall wiederholt. Die Migration erstellt ausschließlich PostGIS und die technische Tabelle `schema_migrations`; sie wird transaktional und serialisiert ausgeführt. Sie ist kein allgemeines Migrationsframework und definiert keine fachlichen Tabellen.

## Lokale Prüfung

Mit installiertem Go 1.27.5:

```sh
cd backend
go fmt ./...
go vet ./...
go test -race -v ./...
go build ./...
```

`TestPostGISIntegration` wird ohne `TEST_DATABASE_URL` und `TEST_DATABASE_PASSWORD` übersprungen. Für diesen Test ausschließlich eine **isolierte, entbehrliche Testdatenbank** verwenden: Er erstellt dort die PostGIS-Erweiterung und `schema_migrations`. Testzugangsdaten nicht in die Shell-Historie, ins Repository oder in Logs übernehmen. Ohne einen tatsächlichen Testlauf ist die Datenbankintegration nicht validiert.

Docker- und Synology-Anleitung: [infra/README.md](../infra/README.md). VS Code empfiehlt die Go-Erweiterung; eine Empfehlung belegt keine Installation. Die Backend-Tasks setzen die jeweiligen Werkzeuge im PATH voraus.
